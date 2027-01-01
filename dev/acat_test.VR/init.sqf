// A crate with a full ACE Arsenal, and actions to change your role
waitUntil {!isNull player && {time > 0}};
acat_test_box = "B_supplyCrate_F" createVehicle (player modelToWorld [0, 3, 0]);
[acat_test_box, true] call ace_arsenal_fnc_initBox;

{
    _x params ["_title", "_medicClass", "_engineer", "_roles"];
    player addAction [_title, {
        (_this select 3) params ["_medicClass", "_engineer", "_roles"];
        player setVariable ["ace_medical_medicClass", _medicClass, true];
        player setVariable ["ACE_isEngineer", _engineer, true];
        player setVariable ["acat_roles", _roles, true];
        hint str ([player] call acat_main_fnc_getRoles);
    }, [_medicClass, _engineer, _roles]];
} forEach [
    ["Rifleman", 0, false, ""],
    ["Medic", 1, false, ""],
    ["Engineer", 0, true, ""],
    ["Squad leader + logistics", 0, false, "sl, logistics"]
];
