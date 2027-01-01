/*
 * Roles of a unit in lower case: those given to it in Eden or by script, plus its ACE / Arma training.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * Roles <ARRAY of STRINGs>
 *
 * Example:
 * player setVariable ["acat_roles", "sl, medic", true];
 * [player] call acat_main_fnc_getRoles
 */
params ["_unit"];

private _roles = _unit getVariable ["acat_roles", ""];
if (_roles isEqualType "") then {
    _roles = [_roles] call acat_main_fnc_parseList;
};
_roles = _roles apply {toLowerANSI _x};

if (acat_main_autoRoles) then {
    private _medicClass = _unit getVariable ["ace_medical_medicClass", parseNumber (_unit getUnitTrait "medic")];
    if (_medicClass >= 1) then {_roles pushBackUnique "medic"};
    if (_medicClass >= 2) then {_roles pushBackUnique "doctor"};
    if ([_unit] call ace_common_fnc_isEngineer) then {_roles pushBackUnique "engineer"};
    if ([_unit] call ace_common_fnc_isEOD) then {_roles pushBackUnique "eod"};
};

_roles
