private _compile = {
    private _path = format ["\x\acat\addons\main\functions\fnc_%1.sqf", _this];
    // Hot reload (dev.sqf) needs functions that can be replaced
    if (isFilePatchingEnabled) then {
        compile preprocessFileLineNumbers _path
    } else {
        compileScript [_path, true]
    };
};
acat_main_fnc_applyFilter = "applyFilter" call _compile;
acat_main_fnc_exportItems = "exportItems" call _compile;
acat_main_fnc_getCategories = "getCategories" call _compile;
acat_main_fnc_getRoles = "getRoles" call _compile;
acat_main_fnc_onClosed = "onClosed" call _compile;
acat_main_fnc_onOpened = "onOpened" call _compile;
acat_main_fnc_parseList = "parseList" call _compile;

acat_main_blocked = []; // items the unit in the open arsenal may not take

// All settings are decided by the server and take effect the next time an arsenal is opened
private _category = localize "STR_acat_main_Category";

[
    "acat_main_enabled",
    "CHECKBOX",
    [localize "STR_acat_main_Setting_Enabled", localize "STR_acat_main_Setting_Enabled_Tooltip"],
    _category,
    true,
    1
] call CBA_fnc_addSetting;

[
    "acat_main_autoRoles",
    "CHECKBOX",
    [localize "STR_acat_main_Setting_AutoRoles", localize "STR_acat_main_Setting_AutoRoles_Tooltip"],
    _category,
    false,
    1
] call CBA_fnc_addSetting;

[
    "acat_main_roleRules",
    "EDITBOX",
    [localize "STR_acat_main_Setting_RoleRules", localize "STR_acat_main_Setting_RoleRules_Tooltip"],
    _category,
    "",
    1
] call CBA_fnc_addSetting;

[
    "acat_main_stripOtherButtons",
    "CHECKBOX",
    [localize "STR_acat_main_Setting_StripOtherButtons", localize "STR_acat_main_Setting_StripOtherButtons_Tooltip"],
    _category,
    true,
    1
] call CBA_fnc_addSetting;

[
    "acat_main_hideButtons",
    "EDITBOX",
    [localize "STR_acat_main_Setting_HideButtons", localize "STR_acat_main_Setting_HideButtons_Tooltip"],
    _category,
    "",
    1
] call CBA_fnc_addSetting;

[
    "acat_main_categories",
    "EDITBOX",
    [localize "STR_acat_main_Setting_Categories", localize "STR_acat_main_Setting_Categories_Tooltip"],
    _category,
    "",
    1
] call CBA_fnc_addSetting;
