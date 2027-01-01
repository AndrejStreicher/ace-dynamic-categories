/*
 * Exports all loaded ACE Arsenal items (grouped with mod names and item types)
 * and existing ACE/mod right-panel buttons as JSON for the ACE Dynamic Categories
 * Helper GUI (tools/category-builder.html).
 *
 * Arguments:
 * 0: Copy JSON to clipboard and show notification <BOOL> (default: true)
 *
 * Return Value:
 * Exported JSON <STRING>
 *
 * Example:
 * call acat_main_fnc_exportItems
 */
params [["_copy", true, [true]]];

private _configItems = uiNamespace getVariable "ace_arsenal_configItems";
if (isNil "_configItems" && {!isNil "ace_arsenal_fnc_scanConfig"}) then {
    call ace_arsenal_fnc_scanConfig;
    _configItems = uiNamespace getVariable "ace_arsenal_configItems";
};

if (isNil "_configItems") exitWith {
    private _err = "[ACAT] ACE Arsenal item cache not available; cannot export items.";
    diag_log text _err;
    if (_copy) then {
        if (is3DEN) then {
            [_err, 1, 5] call BIS_fnc_3DENNotification;
        } else {
            if (hasInterface) then {systemChat _err};
        };
    };
    ""
};

private _fnc_jsonStr = {
    params [["_s", ""]];
    if !(_s isEqualType "") then {_s = str _s};
    private _chars = toArray _s;
    if (_chars findIf {_x < 32 || {_x == 34} || {_x == 92}} == -1) exitWith {
        """" + _s + """"
    };
    private _out = [34];
    {
        switch (true) do {
            case (_x == 34): {_out append [92, 34]};  // \"
            case (_x == 92): {_out append [92, 92]};  // \\
            case (_x == 8):  {_out append [92, 98]};  // \b
            case (_x == 9):  {_out append [92, 116]}; // \t
            case (_x == 10): {_out append [92, 110]}; // \n
            case (_x == 12): {_out append [92, 102]}; // \f
            case (_x == 13): {_out append [92, 114]}; // \r
            case (_x < 32):  {};
            default          {_out pushBack _x};
        };
    } forEach _chars;
    _out pushBack 34;
    toString _out
};

private _cfgWeapons = configFile >> "CfgWeapons";
private _cfgMagazines = configFile >> "CfgMagazines";
private _cfgVehicles = configFile >> "CfgVehicles";
private _cfgGlasses = configFile >> "CfgGlasses";

private _modNameCache = createHashMap;
private _modIdxMap = createHashMap;
private _mods = [];
private _seen = createHashMap;
private _itemJson = [];

private _fnc_addBucket = {
    params ["_map", "_type", "_root"];
    if (isNil "_map") exitWith {};
    {
        private _key = toLowerANSI _x;
        if (_key in _seen) then {continue};
        _seen set [_key, true];

        private _cfg = if (isNil "_root") then {
            private _w = _cfgWeapons >> _x;
            if (isClass _w) then {_w} else {_cfgMagazines >> _x}
        } else {
            _root >> _x
        };
        if !(isClass _cfg) then {continue};

        private _displayName = trim (getText (_cfg >> "displayName"));
        if (_displayName == "") then {_displayName = _x};

        private _addon = _cfg call ace_common_fnc_getAddon;
        private _modName = _modNameCache getOrDefaultCall [_addon, {
            if (_addon == "") exitWith {"Arma 3"};
            private _n = (modParams [_addon, ["name"]]) param [0, ""];
            [_n, [_addon, "Arma 3"] select (_addon == "A3")] select (_n == "")
        }, true];

        private _modIdx = _modIdxMap get _modName;
        if (isNil "_modIdx") then {
            _modIdx = count _mods;
            _mods pushBack _modName;
            _modIdxMap set [_modName, _modIdx];
        };

        _itemJson pushBack ([
            "[",
            [_x] call _fnc_jsonStr,
            ",",
            [_displayName] call _fnc_jsonStr,
            ",",
            str _modIdx,
            ",",
            [_type] call _fnc_jsonStr,
            "]"
        ] joinString "");
    } forEach keys _map;
};

// Process custom-tab eligible buckets first (ACE Arsenal indices 17 & 18)
[_configItems get 17, "misc", nil] call _fnc_addBucket;
[_configItems get 18, "misc_goggles", _cfgGlasses] call _fnc_addBucket;

// Weapons (index 0) and attachments (index 1)
private _weapons = _configItems get 0;
if (!isNil "_weapons") then {
    [_weapons get 0, "weapon_primary", _cfgWeapons] call _fnc_addBucket;
    [_weapons get 1, "weapon_secondary", _cfgWeapons] call _fnc_addBucket;
    [_weapons get 2, "weapon_handgun", _cfgWeapons] call _fnc_addBucket;
};

private _attachments = _configItems get 1;
if (!isNil "_attachments") then {
    [_attachments get 0, "optic", _cfgWeapons] call _fnc_addBucket;
    [_attachments get 1, "rail", _cfgWeapons] call _fnc_addBucket;
    [_attachments get 2, "muzzle", _cfgWeapons] call _fnc_addBucket;
    [_attachments get 3, "bipod", _cfgWeapons] call _fnc_addBucket;
};

// Remaining ACE Arsenal tabs (indices 2..16)
{
    _x params ["_idx", "_type", "_root"];
    [_configItems get _idx, _type, _root] call _fnc_addBucket;
} forEach [
    [2, "magazine", _cfgMagazines],
    [3, "headgear", _cfgWeapons],
    [4, "uniform", _cfgWeapons],
    [5, "vest", _cfgWeapons],
    [6, "backpack", _cfgVehicles],
    [7, "goggles", _cfgGlasses],
    [8, "nvg", _cfgWeapons],
    [9, "binocular", _cfgWeapons],
    [10, "map", _cfgWeapons],
    [11, "compass", _cfgWeapons],
    [12, "radio", _cfgWeapons],
    [13, "watch", _cfgWeapons],
    [14, "terminal", _cfgWeapons],
    [15, "grenade", _cfgMagazines],
    [16, "explosive", _cfgMagazines]
];

// Existing ACE/mod right-panel buttons (prefer unmodified originals if Arsenal is currently open)
private _rawButtons = if (!isNil "acat_main_originalButtons") then {
    acat_main_originalButtons
} else {
    missionNamespace getVariable ["ace_arsenal_customRightPanelButtons", []]
};

private _buttonsJson = [];
{
    if (isNil "_x") then {continue};
    _x params [["_bItems", []], ["_bIcon", ""], ["_bName", ""]];
    private _bItemsJson = (_bItems select {_x isEqualType ""}) apply {[_x] call _fnc_jsonStr};
    _buttonsJson pushBack ([
        "{""name"":",
        [_bName] call _fnc_jsonStr,
        ",""icon"":",
        [_bIcon] call _fnc_jsonStr,
        ",""items"":[",
        _bItemsJson joinString ",",
        "]}"
    ] joinString "");
} forEach _rawButtons;

private _modsJson = _mods apply {[_x] call _fnc_jsonStr};
private _ver = productVersion select 2;
private _armaVer = format ["%1.%2", floor (_ver / 100), _ver mod 100];
private _currentCats = missionNamespace getVariable ["acat_main_categories", ""];
private _hideBtns = missionNamespace getVariable ["acat_main_hideButtons", ""];

// Use joinString rather than format to avoid Arma's 8191-char format limit
private _json = [
    "{""format"":""acat-export"",""version"":1,""armaVersion"":",
    [_armaVer] call _fnc_jsonStr,
    ",""mods"":[",
    _modsJson joinString ",",
    "],""buttons"":[",
    _buttonsJson joinString ",",
    "],""currentCategories"":",
    [_currentCats] call _fnc_jsonStr,
    ",""hideButtons"":",
    [_hideBtns] call _fnc_jsonStr,
    ",""items"":[",
    _itemJson joinString ",",
    "]}"
] joinString "";

if (_copy) then {
    copyToClipboard _json;
    private _msg = format [
        "[ACAT] Exported %1 items (%2 mods) and %3 buttons to clipboard.",
        count _itemJson,
        count _mods,
        count _buttonsJson
    ];
    diag_log text _msg;
    if (is3DEN) then {
        [_msg, 0, 6] call BIS_fnc_3DENNotification;
    } else {
        if (hasInterface) then {systemChat _msg};
    };
};

_json
