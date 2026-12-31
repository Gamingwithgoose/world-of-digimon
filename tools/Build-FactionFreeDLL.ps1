# Run from BuildDLLs.bat on SperanzaHQ. No Manager migrations or realm control.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$repo = Split-Path -Parent $PSScriptRoot
$project = "$HOME\Documents\Codex\2026-12-25\new-chat\digimon-recovery-20261227-140425\manager-project"
$sdk = "$HOME\Documents\Codex\2026-12-24\new-chat\work\sdk"
$realm = 'Z:\Games\CoA Faction Free'
$plugins = "$realm\Core\plugins"
$target = "$plugins\world-of-digimon\world-of-digimon.dll"
$lockPath = "$plugins\plugins.lock"
$utf8 = [Text.UTF8Encoding]::new($false, $true)

function Get-PluginDigest([byte[]]$Bytes) {
    $sha = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($sha.ComputeHash($Bytes)).Replace('-','').ToLowerInvariant() }
    finally { $sha.Dispose() }
}

function Read-PluginBytes([IO.FileStream]$Stream) {
    $Stream.Position = 0
    $memory = [IO.MemoryStream]::new()
    try {
        $Stream.CopyTo($memory)
        return ,$memory.ToArray()
    } finally { $memory.Dispose() }
}

function Write-PluginBytes([IO.FileStream]$Stream, [byte[]]$Bytes) {
    $Stream.Position = 0
    $Stream.Write($Bytes, 0, $Bytes.Length)
    $Stream.SetLength($Bytes.Length)
    $Stream.Flush($true)
}

function Get-FactionFreeAbi {
    $localAbi = (Get-Content -Raw -LiteralPath "$sdk\sdk.json" | ConvertFrom-Json).abiFingerprint
    $serverAbi = (Get-Content -Raw -LiteralPath "$plugins\sdk-source.json" | ConvertFrom-Json).abiFingerprint
    if ($localAbi -notmatch '^[a-f0-9]{64}$' -or $localAbi -ne $serverAbi) {
        throw 'SDK ABI mismatch. Refresh the local Manager SDK for Faction Free before building.'
    }
    return $localAbi
}

function Ensure-AccountFriendsConfig {
    $dir = "$realm\Core\configs\modules"
    $conf = "$dir\mod_account_friends.conf"
    [void][IO.Directory]::CreateDirectory($dir)
    if (Test-Path -LiteralPath $conf -PathType Leaf) {
        $text = [IO.File]::ReadAllText($conf)
        if ($text -notmatch '(?m)^\s*AccountFriends\.RealmId\s*=\s*4\s*$') {
            throw "Faction Free $conf exists but RealmId is not 4. Fix it manually. No install."
        }
        Write-Host "Account friends config verified RealmId 4: $conf"
        return
    }
    $body = "[worldserver]`r`n`r`nAccountFriends.Enable = 1`r`nAccountFriends.RealmId = 4`r`nAccountFriends.RealmName = `"Faction Free - Digimon`"`r`n"
    [IO.File]::WriteAllText($conf, $body, [Text.UTF8Encoding]::new($false))
    Write-Host "Created account friends config RealmId 4: $conf"
}

function Install-FactionFreePlugin([byte[]]$NewDll, [string]$Abi) {
    $guard = $null
    $dll = $null
    $lock = $null
    try {
        # Use the same mutex file as Realm.ps1. An old PID file alone cannot
        # establish whether worldserver is still running on another computer.
        try {
            $guard = [IO.File]::Open("$realm\RealmState\launcher.lock",'OpenOrCreate','ReadWrite','None')
            $dll = [IO.File]::Open($target,'Open','ReadWrite','None')
            $lock = [IO.File]::Open($lockPath,'Open','ReadWrite','None')
        } catch {
            throw "Cannot lock Faction Free for installation. Finish 05 and close Manager plugin operations. $($_.Exception.Message)"
        }
        if ((Get-FactionFreeAbi) -ne $Abi) { throw 'The KANTO SDK changed during compilation.' }
        $oldDll = Read-PluginBytes $dll
        $oldLock = Read-PluginBytes $lock
        $oldHash = Get-PluginDigest $oldDll
        $newHash = Get-PluginDigest $NewDll
        $text = $utf8.GetString($oldLock).TrimStart([char]0xFEFF)
        $records = [regex]::Matches($text,'(?m)^world-of-digimon\|[^\r\n]*')
        $prefix = 'world-of-digimon|world-of-digimon/world-of-digimon.dll|'
        if ($records.Count -ne 1 -or !$records[0].Value.StartsWith($prefix + $oldHash + '|',[StringComparison]::OrdinalIgnoreCase)) {
            throw 'Existing DLL and lock entry disagree, or the plugin path changed. No install.'
        }
        $i = $records[0].Index + $prefix.Length
        $newLock = $utf8.GetBytes($text.Remove($i,64).Insert($i,$newHash))
        $backup = "$realm\Backups\before-digivice-$(Get-Date -Format yyyyMMdd-HHmmss-fff)"
        if (Test-Path -LiteralPath $backup) { throw 'Backup path already exists.' }
        [void][IO.Directory]::CreateDirectory($backup)
        [IO.File]::WriteAllBytes("$backup\world-of-digimon.dll",$oldDll)
        [IO.File]::WriteAllBytes("$backup\plugins.lock",$oldLock)
        if ((Get-FileHash -LiteralPath "$backup\world-of-digimon.dll").Hash -ne $oldHash -or
            (Get-FileHash -LiteralPath "$backup\plugins.lock").Hash -ne (Get-PluginDigest $oldLock)) {
            throw 'Backup failed. No changes installed.'
        }
        Write-Host "Previous DLL and lock saved together in $backup"
        Ensure-AccountFriendsConfig
        try {
            Write-PluginBytes $dll $NewDll
            Write-PluginBytes $lock $newLock
            if ((Get-PluginDigest (Read-PluginBytes $dll)) -ne $newHash -or
                (Get-PluginDigest (Read-PluginBytes $lock)) -ne (Get-PluginDigest $newLock)) {
                throw 'Installed pair differs from build output.'
            }
        } catch {
            $failure = $_.Exception.Message
            $rollback = @()
            try { Write-PluginBytes $dll $oldDll } catch { $rollback += 'DLL' }
            try { Write-PluginBytes $lock $oldLock } catch { $rollback += 'lock' }
            if ($rollback.Count) { throw "Keep realm stopped. Restore BOTH files from $backup. Rollback error on $rollback. $failure" }
            throw "Installation failed. Both previous files restored. $failure"
        }
        Write-Host "Installed $target"
        Write-Host "SHA256 $newHash"
        Write-Host 'plugins.lock updated in UTF-8 without BOM. Start the realm yourself when ready.'
    } finally {
        if ($lock) { $lock.Dispose() }
        if ($dll) { $dll.Dispose() }
        if ($guard) { $guard.Dispose() }
    }
}

$mutex = $null
$owned = $false
$result = 1
try {
    $mutex = [Threading.Mutex]::new($false,'Local\WorldOfDigimonFactionFreeBuild')
    try { $owned = $mutex.WaitOne(0) } catch [Threading.AbandonedMutexException] { $owned = $true }
    if (!$owned) { throw 'Another Faction Free DLL build is open.' }
    # Manager compiles its cached source copy. Include the repo's generated
    # headers in both the staging loop and the pre-install hash checks.
    $sources = @('mod_digivice.cpp','mod_digivice_loader.cpp','mod_account_friends.cpp')
    $headers = @(Get-ChildItem -LiteralPath "$repo\src" -File |
        Where-Object { $_.Extension -in '.h','.hpp','.hxx','.inl' } |
        Select-Object -ExpandProperty Name)
    foreach ($required in @('digivice_species.h','digivice_attacks.h')) {
        if ($headers -notcontains $required) {
            throw "Missing generated header in repo: $repo\src\$required. Restore it before building."
        }
    }
    $sources += $headers
    foreach ($path in @("$project\compile.cmd","$project\CMakeLists.txt","$project\src\adapter.cpp",
                       "$sdk\sdk.json","$plugins\sdk-source.json",$target,$lockPath)) {
        if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw "Required file missing or drive unavailable: $path" }
    }
    $abi = Get-FactionFreeAbi
    Write-Host "Using the Manager x64 project with SDK ABI $abi"
    $hashes = @{}
    foreach ($name in $sources) {
        $source = "$repo\src\$name"
        $cached = "$project\src\src\$name"
        $hashes[$name] = (Get-FileHash -LiteralPath $source).Hash
        [IO.File]::Copy($source,$cached,$true)
        [IO.File]::SetLastWriteTimeUtc($cached,[DateTime]::UtcNow)
    }
    # A fresh build directory prevents installing stale output after a failed build.
    $build = Join-Path $project ("build-ff-" + (Get-Date -Format yyyyMMdd-HHmmss-fff))
    $binary = "$build\mod_world_of_digimon.dll"
    if (Test-Path -LiteralPath $build) { throw 'Build directory already exists.' }
    & "$project\compile.cmd" $sdk $build build
    if ($LASTEXITCODE -ne 0) { throw "Manager compile.cmd failed with exit code $LASTEXITCODE. No install." }
    $newDll = [IO.File]::ReadAllBytes($binary)
    if ($newDll.Length -lt 1024 -or $newDll[0] -ne 77 -or $newDll[1] -ne 90) { throw 'Missing or invalid DLL output.' }
    Write-Host "Compiled $binary"
    Write-Host 'On KANTO, run 05 - Stop Faction Free Realm.bat if running. Wait until it is fully stopped.'
    if ((Read-Host 'Type INSTALL only after Faction Free is stopped. Enter leaves the DLL local') -cne 'INSTALL') {
        throw "No installation requested. Local DLL retained at $binary"
    }
    foreach ($name in $sources) {
        foreach ($path in @("$repo\src\$name","$project\src\src\$name")) {
            if ((Get-FileHash -LiteralPath $path).Hash -ne $hashes[$name]) { throw "Source changed during build: $name. No install." }
        }
    }
    Install-FactionFreePlugin $newDll $abi
    $result = 0
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
} finally {
    if ($owned) { $mutex.ReleaseMutex() }
    if ($mutex) { $mutex.Dispose() }
}
exit $result
