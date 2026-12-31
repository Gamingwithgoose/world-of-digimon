void AddSC_mod_digivice();
void AddSC_mod_account_friends();

void Addmod_digiviceScripts()
{
    AddSC_mod_digivice();
    // Account Friends rides the Faction Free DLL; main realm runs the
    // same code as a standalone account-friends DLL (no Digivice).
    AddSC_mod_account_friends();
}
