class CfgPatches {
    class acat_main {
        name = "ACE Dynamic Categories";
        author = "AndrejStreicher";
        requiredVersion = 2.18;
        requiredAddons[] = {"cba_main", "ace_common", "ace_arsenal"};
        units[] = {};
        weapons[] = {};
        version = 0.1;
        versionStr = "0.1.0";
        versionAr[] = {0, 1, 0};
    };
};

class Extended_PreInit_EventHandlers {
    class acat_main {
        init = "call compileScript ['\x\acat\addons\main\XEH_preInit.sqf']";
    };
};

class Extended_PostInit_EventHandlers {
    class acat_main {
        init = "call compileScript ['\x\acat\addons\main\XEH_postInit.sqf']";
    };
};

#include "ACAT_Categories.hpp"
#include "Cfg3DEN.hpp"
