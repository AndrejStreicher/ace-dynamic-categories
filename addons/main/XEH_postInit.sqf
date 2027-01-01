if (!hasInterface) exitWith {};

["ace_arsenal_displayOpened", {call acat_main_fnc_onOpened}] call CBA_fnc_addEventHandler;
["ace_arsenal_displayClosed", {call acat_main_fnc_onClosed}] call CBA_fnc_addEventHandler;

// The items of a box changed: if it is open, ACE has just loaded all of them again.
// ACE registers its handler for this event earlier, so this one runs after it.
["ace_arsenal_refresh", {
    params ["_box"];
    if (acat_main_blocked isEqualTo [] || {isNull findDisplay 1127001} || {ace_arsenal_currentBox != _box}) exitWith {};
    call acat_main_fnc_applyFilter;
    [true, false] call ace_arsenal_fnc_refresh;
}] call CBA_fnc_addEventHandler;

// Preserve unit roles and synced category modules across respawns
["respawn", {
    params ["_newUnit", "_oldUnit"];
    private _roles = _oldUnit getVariable "acat_roles";
    if (!isNil "_roles") then {
        _newUnit setVariable ["acat_roles", _roles, true];
    };
    {
        if (_oldUnit in synchronizedObjects _x) then {
            _x synchronizeObjectsAdd [_newUnit];
        };
    } forEach allMissionObjects "acat_module_category";
}] call CBA_fnc_addPlayerEventHandler;

if (isFilePatchingEnabled) then {
    call compile preprocessFileLineNumbers "\x\acat\addons\main\dev.sqf";
};
