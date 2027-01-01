/*
 * Roles of a unit in lower case:
 *   1. Explicit roles from Eden attribute or script (acat_roles)
 *   2. Optional automatic roles from ACE / Arma training (acat_main_autoRoles)
 *   3. Optional dynamic keyword rules matched against lobby roleDescription / group callsign (acat_main_roleRules)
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

private _roles = ([_unit getVariable ["acat_roles", ""], false] call acat_main_fnc_parseList) apply {toLower _x};

if (missionNamespace getVariable ["acat_main_autoRoles", false]) then {
    private _medicClass = _unit getVariable ["ace_medical_medicClass", parseNumber (_unit getUnitTrait "medic")];
    if (_medicClass >= 1) then {_roles pushBackUnique "medic"};
    if (_medicClass >= 2) then {_roles pushBackUnique "doctor"};
    if ([_unit] call ace_common_fnc_isEngineer) then {_roles pushBackUnique "engineer"};
    if ([_unit] call ace_common_fnc_isEOD) then {_roles pushBackUnique "eod"};
};

// Dynamic lobby Role Description / squad callsign matching
private _rawRules = trim (missionNamespace getVariable ["acat_main_roleRules", ""]);
if (_rawRules != "") then {
    private _rules = parseSimpleArray _rawRules;
    if (_rules isEqualTo [] && {_rawRules != "[]"}) then {
        diag_log text "[ACAT] Invalid CBA setting acat_main_roleRules (must be a valid SQF simple array)";
    } else {
        private _roleDesc = roleDescription _unit;
        private _atIdx = _roleDesc find "@";
        private _slotName = toLower trim (if (_atIdx >= 0) then {_roleDesc select [0, _atIdx]} else {_roleDesc});
        private _groupTag = toLower (if (_atIdx >= 0) then {_roleDesc select [_atIdx]} else {"@" + groupId group _unit});

        {
            if !(_x isEqualType [] && {count _x >= 2}) then {continue};
            _x params ["_patterns", "_grant"];
            if (_patterns isEqualType "") then {_patterns = [_patterns]};
            if !(_patterns isEqualType []) then {continue};

            private _matched = _patterns findIf {
                if !(_x isEqualType "" && {_x != ""}) then {
                    false
                } else {
                    private _needle = toLower _x;
                    if ((_needle select [0, 1]) == "@") then {
                        _needle in _groupTag
                    } else {
                        _slotName != "" && {_needle in _slotName}
                    }
                }
            } != -1;

            if (_matched) then {
                {
                    _roles pushBackUnique (toLower _x);
                } forEach ([_grant, false] call acat_main_fnc_parseList);
            };
        } forEach _rules;
    };
};

_roles
