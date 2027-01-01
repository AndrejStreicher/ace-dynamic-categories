/*
 * Takes the blocked items out of the open arsenal. Only changes ACE's copy, never the box.
 * Blocked items the unit already carries stay visible, but can only be removed.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 */

// The flat list decides what saved, shared and imported loadouts may contain
private _maps = [ace_arsenal_virtualItemsFlat, ace_arsenal_virtualItemsFlatAll];

// Numbers from ACE's arsenal/defines.hpp. 0 and 1 are weapons and attachments, split up by type
{
    _maps append values (ace_arsenal_virtualItems get _x);
} forEach [0, 1];
for "_index" from 2 to 18 do {
    _maps pushBack (ace_arsenal_virtualItems get _index);
};

{
    private _map = _x;
    {_map deleteAt _x} forEach acat_main_blocked;
} forEach _maps;

// Adds what the unit carries again, marked as not available
call ace_arsenal_fnc_updateUniqueItemsList;
