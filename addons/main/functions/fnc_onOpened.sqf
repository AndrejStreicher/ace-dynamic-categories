/*
 * Sets up the arsenal for the unit it was opened on. ACE raises the event before it draws anything.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 */
#define SLOTS 10 // buttons ACE has room for

call acat_main_fnc_onClosed; // in case the last arsenal did not close properly

if (is3DEN || {!acat_main_enabled}) exitWith {};

if (isNil "ace_arsenal_customRightPanelButtons") then {
    ace_arsenal_customRightPanelButtons = [];
};
acat_main_originalButtons = ace_arsenal_customRightPanelButtons;

private _categories = [acat_main_originalButtons] call acat_main_fnc_getCategories;

// Hide existing ACE/mod buttons specified in settings (by display name or $STR_ key)
private _hidden = ([missionNamespace getVariable ["acat_main_hideButtons", ""], true] call acat_main_fnc_parseList) apply {
    private _resolved = if ((_x select [0, 1]) == "$") then {
        private _loc = localize (_x select [1]);
        [_x, _loc] select (_loc != "")
    } else {
        _x
    };
    toLowerANSI _resolved
};

if (_categories isEqualTo [] && {_hidden isEqualTo []}) exitWith {};

private _unitRoles = [ace_arsenal_center] call acat_main_fnc_getRoles;
private _visible = _categories select {
    private _roles = _x select 3;
    private _synced = _x select 5;
    private _excludeRoles = _x select 6;
    if (_excludeRoles arrayIntersect _unitRoles isNotEqualTo []) then {
        false
    } else {
        (_roles isEqualTo [] && {_synced isEqualTo []})
        || {_roles arrayIntersect _unitRoles isNotEqualTo []}
        || {ace_arsenal_center in _synced}
    }
};

// An item in several categories is available if the unit sees any of them
private _claimed = createHashMap;
{_claimed insert [true, _x select 4, []]} forEach _categories;
private _blocked = +_claimed;
{
    {_blocked deleteAt _x} forEach (_x select 4);
} forEach _visible;
acat_main_blocked = keys _blocked;

if (acat_main_blocked isNotEqualTo []) then {
    call acat_main_fnc_applyFilter;
};

private _stripOther = missionNamespace getVariable ["acat_main_stripOtherButtons", true];
private _buttons = [];
_buttons resize SLOTS;
{
    if (isNil "_x" || {(toLowerANSI (_x select 2)) in _hidden}) then {continue};
    private _button = +_x;
    private _items = _button select 0;
    private _left = if (_stripOther) then {
        _items select {!(_x in _claimed)}
    } else {
        _items select {!(_x in _blocked)}
    };
    if (_left isEqualTo [] && {_items isNotEqualTo []}) then {continue};
    _button set [0, _left];
    _buttons set [_forEachIndex, _button];
} forEach acat_main_originalButtons;

// ACE shows only these under such buttons. Weapons, mines, clothing... stay in their usual tabs
private _miscItems = ace_arsenal_virtualItems get 17;
private _miscGoggles = ace_arsenal_virtualItems get 18;
{
    _x params ["_id", "_name", "_icon", "", "_items"];
    if (_items findIf {_x in _miscItems || {_x in _miscGoggles}} == -1) then {continue};

    private _slot = _buttons findIf {isNil "_x"};
    if (_slot == -1) then {
        diag_log text format ["[ACAT] No free button for category %1, its items are under Misc", _id];
        continue;
    };
    _buttons set [_slot, [_items, _icon, _name, false]];
} forEach _visible;

ace_arsenal_customRightPanelButtons = _buttons;
