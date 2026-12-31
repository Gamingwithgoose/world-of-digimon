#include "CoaPluginApi.h"

// Forward declaration of canonical upstream master loader
void Addmod_account_friendsScripts();

namespace
{
    bool Register()
    {
        Addmod_account_friendsScripts();
        return true;
    }

    bool Startup()
    {
        return true;
    }

    void Stopping()
    {
    }

    bool Drain()
    {
        return true;
    }

    void Finalize()
    {
    }
}

COA_PLUGIN_DEFINE("account-friends", "ext", Register, Startup, Stopping, Drain, Finalize)
