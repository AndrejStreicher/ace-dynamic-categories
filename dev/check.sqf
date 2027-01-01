// Opens the arsenal as each role and compares what is available. Needs the mission acat_test.VR:
//   arma-dev.sh query . dev/check.sqf 40
// Every line must end in "ok"
acat_test_log = {
    params ["_what", "_ok"];
    [_what, ["FAILED", "ok"] select _ok] call DEVLOG;
};
acat_test_run = {
    params ["_todo"];
    if (_todo isEqualTo []) exitWith {
        player setVariable ["ace_medical_medicClass", nil, true];
        player setVariable ["ACE_isEngineer", nil, true];
        DEVDONE;
    };
    (_todo deleteAt 0) params ["_title", "_medicClass", "_engineer", "_expected"];
    player setVariable ["ace_medical_medicClass", _medicClass, true];
    player setVariable ["ACE_isEngineer", _engineer, true];
    acat_test_buttonsBefore = str ace_arsenal_customRightPanelButtons;
    [acat_test_box, player] call ace_arsenal_fnc_openBox;

    [{
        params ["_todo", "_title", "_expected"];
        private _fnc_compare = {
            params ["_when"];
            {
                _x params ["_item", "_available"];
                private _class = _item call ace_common_fnc_getConfigName;
                if (_class == "") then {continue}; // mod not loaded
                [format ["%1, %2: %3", _title, _when, _item], (_class in ace_arsenal_virtualItemsFlat) isEqualTo _available] call acat_test_log;
            } forEach _expected;
        };
        ["opened"] call _fnc_compare;
        [_title, "buttons", ace_arsenal_customRightPanelButtons apply {if (isNil "_x") then {"-"} else {_x select 2}}] call DEVLOG;

        // A change of the box must not bring the blocked items back
        [acat_test_box, ["ACE_surgicalKit", "MineDetector"]] call ace_arsenal_fnc_addVirtualItems;
        ["box changed"] call _fnc_compare;

        findDisplay 1127001 closeDisplay 2;
        [{
            params ["_todo", "_title"];
            [_title + ", closed: buttons restored", str ace_arsenal_customRightPanelButtons isEqualTo acat_test_buttonsBefore] call acat_test_log;
            [_todo] call acat_test_run;
        }, [_todo, _title], 1] call CBA_fnc_waitAndExecute;
    }, [_todo, _title, _expected], 2] call CBA_fnc_waitAndExecute;
};
[[
    ["Rifleman", 0, false, [["ACE_fieldDressing", true], ["ACE_WaterBottle", true], ["kat_IV_16", true], ["ACE_surgicalKit", false], ["kat_AED", false], ["MineDetector", false], ["ATMine_Range_Mag", false]]],
    ["Medic", 1, false, [["ACE_fieldDressing", true], ["ACE_surgicalKit", true], ["kat_AED", true], ["MineDetector", false]]],
    ["Engineer", 0, true, [["ACE_fieldDressing", true], ["ACE_surgicalKit", false], ["MineDetector", true], ["ATMine_Range_Mag", true]]]
]] call acat_test_run;
