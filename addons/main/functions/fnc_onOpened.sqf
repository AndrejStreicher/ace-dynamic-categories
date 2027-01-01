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

private _categories = call acat_main_fnc_getCategories;
private _unitRoles = [ace_arsenal_center] call acat_main_fnc_getRoles;
private _visible = _categories select {
    private _roles = _x select 3;
    _roles isEqualTo [] || {_roles arrayIntersect _unitRoles isNotEqualTo []}
};

// An item in several categories is available if the unit sees any of them
private _claimed = createHashMap;
{_claimed insert [true, _x select 4, []]} forEach _categories;
private _blocked = +_claimed;
{
    {_blocked deleteAt _x} forEach (_x select 4);
} forEach _visible;
acat_main_blocked = keys _blocked;

call acat_main_fnc_applyFilter;

// Buttons. Those of ACE and other mods keep their position and lose the items that moved to a category
if (isNil "ace_arsenal_customRightPanelButtons") then {
    ace_arsenal_customRightPanelButtons = [];
};
acat_main_originalButtons = ace_arsenal_customRightPanelButtons;

// ACE gives its buttons no ID, only a translated name. Their items go to Misc
private _hidden = [];
if (acat_main_hideAceMedical) then {_hidden pushBack localize "STR_ACE_Medical_Treatment_medicalTab"};
if (acat_main_hideAceFieldRations) then {_hidden pushBack localize "STR_ACE_Field_Rations_DisplayName"};
_hidden = _hidden - [""]; // ACE addon not loaded

private _buttons = [];
_buttons resize SLOTS;
{
    if (isNil "_x" || {(_x select 2) in _hidden}) then {continue};
    private _button = +_x;
    private _items = _button select 0;
    private _left = _items select {!(_x in _claimed)};
    if (_left isEqualTo [] && {_items isNotEqualTo []}) then {continue};
    _button set [0, _left];
    _buttons set [_forEachIndex, _button];
} forEach acat_main_originalButtons;

// ACE shows only these under such buttons. Weapons, mines, clothing... stay in their usual tabs
private _miscItems = ace_arsenal_virtualItems get 17;
private _miscGoggles = ace_arsenal_virtualItems get 18;
{
    _x params ["_class", "_name", "_icon", "", "_items"];
    if (_items findIf {_x in _miscItems || {_x in _miscGoggles}} == -1) then {continue};

    private _slot = _buttons findIf {isNil "_x"};
    if (_slot == -1) then {
        diag_log text format ["[ACAT] No free button for category %1, its items are under Misc", _class];
        continue;
    };
    _buttons set [_slot, [_items, _icon, _name, false]];
} forEach _visible;

ace_arsenal_customRightPanelButtons = _buttons;
