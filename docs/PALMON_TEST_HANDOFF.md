# World of Digimon — Palmon Test Integration Handoff (Codex)

Complete job: Palmon selectable partner on Faction Free, testable by Trey
in game. Codex builds/installs; Trey tests in game and reports back.
Codex does not view or test in game.

## Package
`world-of-digimon-palmon-test.zip` — extract `world-of-digimon/` contents
over repo root `C:\Users\maver\OneDrive\Documents\GitHub\world-of-digimon`.
Palmon binaries are NOT in the zip; they already live in
`client\palmon\` (Palmon.m2 791,962, Palmon00.skin, Palmon.blp,
INV_Digimon_Palmon.blp, Palmon.gltf). Assets stay local/private; GitHub
push route is UTF-8 text only, binaries never push.

## IDs assigned (audit DB + client DBC before applying)
- Palmon creature/display/model **977202** (Agumon 977200, Greymon 977201)
- Poison Ivy spell **977309** (spells 977300-977308 in use; Pepper Breath
  977306, Claw 977307 shared melee, Mega Flame 977308)
- DisplayScale **1.15** (base 1.022 yd -> ~1.18 yd tip, Agumon waist-high
  parity 1.15 yd), family 11 Ferocity, BoundingRadius 0.35, CombatReach 1.5

## Steps
1. Apply plugin changes per `docs/PALMON_INTEGRATION.md` in zip: species
   table, Palmon gossip action 202, Poison Ivy 977309 learn+gate,
   color auto-open login queue, relog animation reload, summon roar,
   follow-revert reapply, stat-compounding fix, projectile cast-stand
   for Pepper Breath/Mega Flame/Poison Ivy.
2. Audit IDs 977202/977309 in acore_world_factionfree + client DBCs;
   audit SpellCastTimes for 1633 ms index (add row if missing), SpellIcon
   row for INV_Digimon_Palmon, nature projectile visual donor. Set the
   three @ variables at top of `mod_digivice_palmon.sql`. Do not ship
   cast index 0.
3. Build DLL local SDK, ABI fingerprint check vs
   `Core\plugins\sdk-source.json`, back up DLLs + plugins.lock
   (UTF-8 no BOM), install Faction Free only. Main Descension untouched.
4. SQL order: Travel Permit base if needed -> `mod_digivice.sql` ->
   `mod_digivice_palmon.sql`. Never Manager SQL (maps to main realm).
   Never spell 483 on Digivice/permit.
5. MPQ rebuild (client closed, back up previous patch-ZZZZZZZ.MPQ):
   add `Creature\Digimon\Palmon\Palmon.m2`, `Palmon00.skin`,
   `Palmon.blp`; `Interface\Icons\INV_Digimon_Palmon.blp`;
   CreatureModelData/DisplayInfo rows 977202 mirroring SQL stream rows;
   Spell.dbc row 977309 mirroring spell_dbc; SpellIcon row; SpellCastTimes
   row if added. Keep patch-ZZZZZZL.MPQ intact. Park Digimon MPQ before
   normal CoA / Faction Free enable script; re-enable Faction Free first,
   then restore archive. Rebuild MPQ after any client update.
6. Portrait addon: copy `client\addons\DigimonPortrait\` to client
   `Interface\AddOns\DigimonPortrait\`.
7. Restart Faction Free via numbered bats (05 stop / 04 start), check
   Errors.log for 977202/977309, stream row counts, plugins ready.
8. Tell Trey to test. Report exactly what changed + audit results.

## Trey test checklist
- Fresh character: Digivice granted, color menu auto-opens after login;
  relog before choosing color -> auto-opens again; after color -> never.
- Partner menu lists Agumon + Palmon; pick Palmon, summon right-rear,
  waist-high, mugshot portrait in pet frame.
- Idle/walk/run/stop/turn: stride, foot contact, no slide/T-pose.
- Claw melee animation; Poison Ivy: stands still, vines extend, projectile
  releases, then movement resumes; autocast toggle works.
- Pepper Breath/Mega Flame cast-stand on Agumon/Greymon character.
- Summon roar, no whoosh/slash. Relog with partner out: no stale
  attacking/running-in-place.
- Combat then return: follow settles right-rear, not left.
- Dismiss/resummon, death/revive, Mend/Feed, hard block hunter/warlock alt.
- Greymon level-ups: stats 1.5x, no compounding.
- Evolution at 21: pop-in/roar observation.

## Unverified going in
Plugin uncompiled (existing TODO-verify API list), DB/DBC ID audit,
SpellCastTimes/Icon/visual donors, pet AI cast halt, MoveFollow override,
portrait square-corner crop (circular-alpha BLP if needed), Palmon
in-game scale/stride. Fix pass 1 (75c6c6f) also still uncompiled/
uninstalled — this build includes it; test both together.
