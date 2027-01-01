/*
 * Enabled categories with the changes from the settings.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Categories <ARRAY of [class, name, icon, roles, items]>
 */
private _configs = "true" configClasses (configFile >> "ACAT_Categories");

// Spelling as in the config, which is what ACE Arsenal uses. Drops classes that do not exist
private _fnc_resolve = {
    (_this apply {_x call ace_common_fnc_getConfigName}) select {_x != ""}
};
private _fnc_setting = {
    params ["_config", "_suffix"];
    missionNamespace getVariable [format ["acat_main_%1_%2", configName _config, _suffix], ""]
};

private _listed = createHashMap; // items of all categories, also the disabled ones
private _itemsOf = _configs apply {
    private _config = _x;
    private _added = [[_config, "add"] call _fnc_setting] call acat_main_fnc_parseList;
    {
        if ((_x call ace_common_fnc_getConfigName) == "") then {
            diag_log text format ["[ACAT] Category %1: item %2 does not exist", configName _config, _x];
        };
    } forEach _added;

    private _removed = ([[_config, "remove"] call _fnc_setting] call acat_main_fnc_parseList) call _fnc_resolve;
    private _items = ((getArray (_config >> "items") + _added) call _fnc_resolve) - _removed;
    _items = _items arrayIntersect _items;
    _listed insert [true, _items, []];
    [_items, _removed]
};

private _categories = [];
{
    private _class = configName _x;
    if !(missionNamespace getVariable [format ["acat_main_%1_enabled", _class], true]) then {continue};

    (_itemsOf select _forEachIndex) params ["_items", "_removed"];

    if (getNumber (_x >> "otherMedical") == 1) then {
        private _medical = uiNamespace getVariable ["ace_medical_treatment_treatmentItems", createHashMap];
        _medical = if (_medical isEqualType {}) then {call _medical} else {keys _medical}; // code in older ACE versions
        _medical = (_medical call _fnc_resolve) - _removed - (getArray (_x >> "otherMedicalExcept") call _fnc_resolve);
        _items = _items + (_medical select {!(_x in _listed)});
        _items = _items arrayIntersect _items;
    };

    private _name = [_x, "name"] call _fnc_setting;
    if (_name == "") then {_name = getText (_x >> "name")};

    private _roles = ([[_x, "roles"] call _fnc_setting] call acat_main_fnc_parseList) apply {toLowerANSI _x};

    _categories pushBack [_class, _name, getText (_x >> "icon"), _roles, _items];
} forEach _configs;

_categories
