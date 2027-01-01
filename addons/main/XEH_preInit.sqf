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
    true,
    1
] call CBA_fnc_addSetting;

[
    "acat_main_hideAceMedical",
    "CHECKBOX",
    [localize "STR_acat_main_Setting_HideAceMedical", localize "STR_acat_main_Setting_HideAce_Tooltip"],
    _category,
    false,
    1
] call CBA_fnc_addSetting;

[
    "acat_main_hideAceFieldRations",
    "CHECKBOX",
    [localize "STR_acat_main_Setting_HideAceFieldRations", localize "STR_acat_main_Setting_HideAce_Tooltip"],
    _category,
    false,
    1
] call CBA_fnc_addSetting;

{
    private _prefix = "acat_main_" + configName _x;
    private _subCategory = [_category, getText (_x >> "name")];

    [
        _prefix + "_enabled",
        "CHECKBOX",
        [localize "STR_acat_main_Setting_CategoryEnabled", localize "STR_acat_main_Setting_CategoryEnabled_Tooltip"],
        _subCategory,
        true,
        1
    ] call CBA_fnc_addSetting;

    {
        _x params ["_suffix", "_title", "_tooltip", "_default"];
        [_prefix + _suffix, "EDITBOX", [_title, _tooltip], _subCategory, _default, 1] call CBA_fnc_addSetting;
    } forEach [
        ["_name", localize "STR_acat_main_Setting_Name", localize "STR_acat_main_Setting_Name_Tooltip", ""],
        ["_roles", localize "STR_acat_main_Setting_Roles", localize "STR_acat_main_Setting_Roles_Tooltip", getArray (_x >> "roles") joinString ", "],
        ["_add", localize "STR_acat_main_Setting_Add", localize "STR_acat_main_Setting_Add_Tooltip", ""],
        ["_remove", localize "STR_acat_main_Setting_Remove", localize "STR_acat_main_Setting_Remove_Tooltip", ""]
    ];
} forEach ("true" configClasses (configFile >> "ACAT_Categories"));
