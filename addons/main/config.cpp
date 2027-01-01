class CfgPatches {
    class acat_main {
        name = "ACE Dynamic Categories";
        author = "AndrejStreicher";
        requiredVersion = 2.18;
        requiredAddons[] = {"cba_main", "ace_common", "ace_arsenal", "A3_Modules_F"};
        units[] = {"acat_module_category"};
        weapons[] = {};
        version = 0.2;
        versionStr = "0.2.0";
        versionAr[] = {0, 2, 0};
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

// Empty by default; other addons or mission description.ext can define classes here.
class ACAT_Categories {};

#include "Cfg3DEN.hpp"
#include "CfgVehicles.hpp"
#include "Display3DEN.hpp"
