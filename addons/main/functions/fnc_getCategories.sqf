/*
 * Collects and resolves all enabled dynamic categories from:
 *   1. configFile >> "ACAT_Categories"        (optional 3rd-party addons)
 *   2. missionConfigFile >> "ACAT_Categories" (mission description.ext)
 *   3. Eden Editor modules                    (acat_module_category)
 *   4. CBA setting                            (acat_main_categories)
 *
 * Later sources with the same category ID override earlier ones.
 *
 * Arguments:
 * 0: Original ACE/mod right-panel buttons <ARRAY> (default: [])
 *
 * Return Value:
 * Categories <ARRAY of [id, name, icon, roles, items, syncedUnits, excludeRoles]>
 */
#define DEFAULT_ICON "\z\ace\addons\arsenal\data\iconCustom.paa"

params [["_originalButtons", []]];

private _fnc_localize = {
    params ["_text"];
    if (_text isEqualType "" && {(_text select [0, 1]) == "$"}) then {
        private _loc = localize (_text select [1]);
        [_text, _loc] select (_loc != "")
    } else {
        _text
    }
};

// Spelling as in the config, which is what ACE Arsenal uses. Drops classes that do not exist
private _fnc_resolve = {
    (_this apply {_x call ace_common_fnc_getConfigName}) select {_x != ""}
};

private _fnc_readConfigList = {
    params ["_entry", "_allowSpaces"];
    if (isArray _entry) exitWith {[getArray _entry, _allowSpaces] call acat_main_fnc_parseList};
    if (isText _entry) exitWith {[getText _entry, _allowSpaces] call acat_main_fnc_parseList};
    []
};

private _order = [];
private _byId = createHashMap;

private _fnc_upsert = {
    params ["_def"];
    private _key = toLowerANSI (_def get "id");
    if !(_key in _byId) then {
        _order pushBack _key;
    };
    _byId set [_key, _def];
};

// 1 & 2. Addon configs and mission description.ext
{
    {
        private _id = configName _x;
        private _enabled = if (isNumber (_x >> "enabled")) then {getNumber (_x >> "enabled") > 0} else {true};
        private _name = [getText (_x >> "name")] call _fnc_localize;
        if (_name == "") then {_name = _id};
        private _icon = trim (getText (_x >> "icon"));
        if (_icon == "") then {_icon = DEFAULT_ICON};
        private _roles = ([_x >> "roles", false] call _fnc_readConfigList) apply {toLower _x};
        private _excludeRoles = ([_x >> "excludeRoles", false] call _fnc_readConfigList) apply {toLower _x};
        private _items = [_x >> "items", false] call _fnc_readConfigList;
        private _fromButtons = ([_x >> "fromButtons", true] call _fnc_readConfigList) apply {toLowerANSI ([_x] call _fnc_localize)};
        private _onlyUnclaimed = if (isNumber (_x >> "onlyUnclaimed")) then {getNumber (_x >> "onlyUnclaimed") > 0} else {false};
        private _exclude = [_x >> "exclude", false] call _fnc_readConfigList;

        [createHashMapFromArray [
            ["id", _id],
            ["enabled", _enabled],
            ["name", _name],
            ["icon", _icon],
            ["roles", _roles],
            ["excludeRoles", _excludeRoles],
            ["items", _items],
            ["fromButtons", _fromButtons],
            ["onlyUnclaimed", _onlyUnclaimed],
            ["exclude", _exclude],
            ["synced", []]
        ]] call _fnc_upsert;
    } forEach ("true" configClasses (_x >> "ACAT_Categories"));
} forEach [configFile, missionConfigFile];

// 3. Eden Editor category modules
{
    private _id = trim (_x getVariable ["acat_id", ""]);
    if (_id == "") then {_id = format ["__module_%1", _forEachIndex]};
    private _enabled = _x getVariable ["acat_enabled", true];
    if (_enabled isEqualType 0) then {_enabled = _enabled > 0};
    private _name = [trim (_x getVariable ["acat_name", ""])] call _fnc_localize;
    if (_name == "") then {_name = _id};
    private _icon = trim (_x getVariable ["acat_icon", ""]);
    if (_icon == "") then {_icon = DEFAULT_ICON};
    private _roles = ([_x getVariable ["acat_roles", ""], false] call acat_main_fnc_parseList) apply {toLower _x};
    private _excludeRoles = ([_x getVariable ["acat_excludeRoles", ""], false] call acat_main_fnc_parseList) apply {toLower _x};
    private _items = [_x getVariable ["acat_items", ""], false] call acat_main_fnc_parseList;
    private _fromButtons = ([_x getVariable ["acat_fromButtons", ""], true] call acat_main_fnc_parseList) apply {toLowerANSI ([_x] call _fnc_localize)};
    private _onlyUnclaimed = _x getVariable ["acat_onlyUnclaimed", false];
    if (_onlyUnclaimed isEqualType 0) then {_onlyUnclaimed = _onlyUnclaimed > 0};
    private _exclude = [_x getVariable ["acat_exclude", ""], false] call acat_main_fnc_parseList;
    private _synced = (synchronizedObjects _x) select {_x isKindOf "CAManBase"};

    [createHashMapFromArray [
        ["id", _id],
        ["enabled", _enabled],
        ["name", _name],
        ["icon", _icon],
        ["roles", _roles],
        ["excludeRoles", _excludeRoles],
        ["items", _items],
        ["fromButtons", _fromButtons],
        ["onlyUnclaimed", _onlyUnclaimed],
        ["exclude", _exclude],
        ["synced", _synced]
    ]] call _fnc_upsert;
} forEach allMissionObjects "acat_module_category";

// 4. CBA definition string (SQF simple array: compact positional or key-value pairs)
private _rawText = trim (missionNamespace getVariable ["acat_main_categories", ""]);
if (_rawText != "") then {
    private _parsed = parseSimpleArray _rawText;
    if (_parsed isEqualTo [] && {_rawText != "[]"}) then {
        diag_log text "[ACAT] Invalid CBA setting acat_main_categories (must be a valid SQF simple array)";
    } else {
        {
            if !(_x isEqualType [] && {_x isNotEqualTo []}) then {
                diag_log text format ["[ACAT] Invalid category entry at index %1 in acat_main_categories", _forEachIndex];
                continue;
            };

            if ((_x select 0) isEqualType []) then {
                // Key-value format: [["id", ...], ["name", ...], ["roles", ...], ["excludeRoles", ...], ["items", ...], ...]
                private _kv = createHashMap;
                {
                    if (_x isEqualType [] && {count _x >= 2} && {(_x select 0) isEqualType ""}) then {
                        _kv set [toLowerANSI (_x select 0), _x select 1];
                    };
                } forEach _x;

                private _rawId = _kv getOrDefault ["id", ""];
                private _id = if (_rawId isEqualType "") then {trim _rawId} else {""};
                if (_id == "") then {_id = format ["__cba_%1", _forEachIndex]};
                private _key = toLowerANSI _id;

                // If overriding an existing ID, start from its values so partial overrides work
                private _def = if (_key in _byId) then {
                    +(_byId get _key)
                } else {
                    createHashMapFromArray [
                        ["id", _id],
                        ["enabled", true],
                        ["name", _id],
                        ["icon", DEFAULT_ICON],
                        ["roles", []],
                        ["excludeRoles", []],
                        ["items", []],
                        ["fromButtons", []],
                        ["onlyUnclaimed", false],
                        ["exclude", []],
                        ["synced", []]
                    ]
                };

                if ("enabled" in _kv) then {
                    private _v = _kv get "enabled";
                    _def set ["enabled", if (_v isEqualType 0) then {_v > 0} else {_v isEqualTo true}];
                };
                if ("name" in _kv) then {
                    private _v = _kv get "name";
                    if (_v isEqualType "") then {
                        _v = [trim _v] call _fnc_localize;
                        if (_v != "") then {_def set ["name", _v]};
                    };
                };
                if ("icon" in _kv) then {
                    private _v = _kv get "icon";
                    if (_v isEqualType "") then {
                        _v = trim _v;
                        _def set ["icon", [DEFAULT_ICON, _v] select (_v != "")];
                    };
                };
                if ("roles" in _kv) then {
                    _def set ["roles", ([_kv get "roles", false] call acat_main_fnc_parseList) apply {toLower _x}];
                };
                if ("excluderoles" in _kv) then {
                    _def set ["excludeRoles", ([_kv get "excluderoles", false] call acat_main_fnc_parseList) apply {toLower _x}];
                };
                if ("items" in _kv) then {
                    _def set ["items", [_kv get "items", false] call acat_main_fnc_parseList];
                };
                if ("frombuttons" in _kv) then {
                    _def set ["fromButtons", ([_kv get "frombuttons", true] call acat_main_fnc_parseList) apply {toLowerANSI ([_x] call _fnc_localize)}];
                };
                if ("onlyunclaimed" in _kv) then {
                    private _v = _kv get "onlyunclaimed";
                    _def set ["onlyUnclaimed", if (_v isEqualType 0) then {_v > 0} else {_v isEqualTo true}];
                };
                if ("exclude" in _kv) then {
                    _def set ["exclude", [_kv get "exclude", false] call acat_main_fnc_parseList];
                };

                [_def] call _fnc_upsert;
            } else {
                // Compact positional format: [name, icon, roles, items, (optional exclude)]
                _x params [["_name", "", [""]], ["_icon", "", [""]], ["_roles", []], ["_items", []], ["_exclude", []]];
                private _id = format ["__cba_%1", _forEachIndex];
                _name = [trim _name] call _fnc_localize;
                if (_name == "") then {_name = _id};
                _icon = trim _icon;
                if (_icon == "") then {_icon = DEFAULT_ICON};

                [createHashMapFromArray [
                    ["id", _id],
                    ["enabled", true],
                    ["name", _name],
                    ["icon", _icon],
                    ["roles", ([_roles, false] call acat_main_fnc_parseList) apply {toLower _x}],
                    ["excludeRoles", []],
                    ["items", [_items, false] call acat_main_fnc_parseList],
                    ["fromButtons", []],
                    ["onlyUnclaimed", false],
                    ["exclude", [_exclude, false] call acat_main_fnc_parseList],
                    ["synced", []]
                ]] call _fnc_upsert;
            };
        } forEach _parsed;
    };
};

// Index original ACE/mod buttons by lowercase display name for fromButtons
private _buttonItemsMap = createHashMap;
{
    if (isNil "_x") then {continue};
    private _bName = toLowerANSI (_x select 2);
    private _bItems = (_x select 0) call _fnc_resolve;
    _buttonItemsMap set [_bName, (_buttonItemsMap getOrDefault [_bName, []]) + _bItems];
} forEach _originalButtons;

private _enabledDefs = (_order apply {_byId get _x}) select {_x get "enabled"};

// Pass 1: resolve explicit items and record them for optional onlyUnclaimed filtering
private _explicitlyListed = createHashMap;
{
    private _id = _x get "id";
    private _rawItems = _x get "items";
    {
        if ((_x call ace_common_fnc_getConfigName) == "") then {
            diag_log text format ["[ACAT] Category %1: item %2 does not exist", _id, _x];
        };
    } forEach _rawItems;

    private _exclude = (_x get "exclude") call _fnc_resolve;
    private _items = (_rawItems call _fnc_resolve) - _exclude;
    _items = _items arrayIntersect _items;
    _explicitlyListed insert [true, _items, []];

    _x set ["resolvedItems", _items];
    _x set ["resolvedExclude", _exclude];
} forEach _enabledDefs;

// Pass 2: pull items from referenced ACE/mod buttons (all items by default, or only unclaimed)
private _categories = [];
{
    private _items = _x get "resolvedItems";
    private _exclude = _x get "resolvedExclude";
    private _fromButtons = _x get "fromButtons";

    if (_fromButtons isNotEqualTo []) then {
        private _pulled = [];
        {
            _pulled append (_buttonItemsMap getOrDefault [_x, []]);
        } forEach _fromButtons;
        _pulled = _pulled - _exclude;
        if (_x get "onlyUnclaimed") then {
            _pulled = _pulled select {!(_x in _explicitlyListed)};
        };
        _items = (_items + _pulled) arrayIntersect (_items + _pulled);
    };

    _categories pushBack [
        _x get "id",
        _x get "name",
        _x get "icon",
        _x get "roles",
        _items,
        _x get "synced",
        _x get "excludeRoles"
    ];
} forEach _enabledDefs;

_categories
