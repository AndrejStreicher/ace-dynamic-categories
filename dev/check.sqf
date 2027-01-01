// Automated live check for dynamic categories. Needs the mission acat_test.VR:
//   arma-dev.sh query . dev/check.sqf 40
// Every assertion line must end in "ok"
acat_test_log = {
    params ["_what", "_ok"];
    [_what, ["FAILED", "ok"] select _ok] call DEVLOG;
};

acat_test_saved = [
    missionNamespace getVariable ["acat_main_enabled", true],
    missionNamespace getVariable ["acat_main_autoRoles", false],
    missionNamespace getVariable ["acat_main_roleRules", ""],
    missionNamespace getVariable ["acat_main_stripOtherButtons", true],
    missionNamespace getVariable ["acat_main_hideButtons", ""],
    missionNamespace getVariable ["acat_main_categories", ""],
    player getVariable "acat_roles",
    player getVariable "ace_medical_medicClass",
    player getVariable "ACE_isEngineer",
    groupId group player
];

acat_test_cleanup = {
    acat_test_saved params ["_en", "_auto", "_rr", "_strip", "_hide", "_cats", "_roles", "_med", "_eng", "_gid"];
    acat_main_enabled = _en;
    acat_main_autoRoles = _auto;
    acat_main_roleRules = _rr;
    acat_main_stripOtherButtons = _strip;
    acat_main_hideButtons = _hide;
    acat_main_categories = _cats;
    player setVariable ["acat_roles", _roles, true];
    player setVariable ["ace_medical_medicClass", _med, true];
    player setVariable ["ACE_isEngineer", _eng, true];
    group player setGroupId [_gid];
    if (!isNil "acat_test_mod" && {!isNull acat_test_mod}) then {deleteVehicle acat_test_mod};
    DEVDONE;
};

acat_test_runCase = {
    params ["_cases"];
    if (_cases isEqualTo []) exitWith {call acat_test_cleanup};

    (_cases deleteAt 0) params ["_title", "_setup", "_check"];
    call _setup;
    acat_test_buttonsBefore = str ace_arsenal_customRightPanelButtons;
    [acat_test_box, player] call ace_arsenal_fnc_openBox;

    [{
        params ["_cases", "_title", "_check"];
        [_title] call _check;
        findDisplay 1127001 closeDisplay 2;

        [{
            params ["_cases", "_title"];
            [_title + " | closed: buttons restored", str ace_arsenal_customRightPanelButtons isEqualTo acat_test_buttonsBefore] call acat_test_log;
            [_cases] call acat_test_runCase;
        }, [_cases, _title], 1] call CBA_fnc_waitAndExecute;
    }, [_cases, _title, _check], 1.5] call CBA_fnc_waitAndExecute;
};

[[
    // 1. Completely empty by default: nothing blocked, original buttons untouched
    [
        "Empty defaults",
        {
            acat_main_enabled = true;
            acat_main_autoRoles = false;
            acat_main_roleRules = "";
            acat_main_stripOtherButtons = true;
            acat_main_hideButtons = "";
            acat_main_categories = "";
            player setVariable ["acat_roles", "", true];
        },
        {
            params ["_t"];
            [_t + " | no blocked items", acat_main_blocked isEqualTo []] call acat_test_log;
            [_t + " | ACE_surgicalKit available", "ACE_surgicalKit" in ace_arsenal_virtualItemsFlat] call acat_test_log;
            [_t + " | buttons unchanged", str ace_arsenal_customRightPanelButtons isEqualTo acat_test_buttonsBefore] call acat_test_log;
        }
    ],
    // 2. Dynamic CBA categories: excludeRoles + fromButtons (all medical items for medic, single tab per role)
    [
        "CBA single-tab split (infantry)",
        {
            acat_main_stripOtherButtons = true;
            acat_main_hideButtons = "$STR_ACE_Medical_Treatment_medicalTab";
            acat_main_categories = str [
                [
                    ["id", "med_inf"],
                    ["name", "Medical - Infantry"],
                    ["icon", "\A3\ui_f\data\igui\cfg\actions\heal_ca.paa"],
                    ["roles", []],
                    ["excludeRoles", ["medic"]],
                    ["items", ["ACE_fieldDressing", "ACE_tourniquet"]]
                ],
                [
                    ["id", "med_doc"],
                    ["name", "Medical - Medic"],
                    ["roles", ["medic"]],
                    ["fromButtons", ["$STR_ACE_Medical_Treatment_medicalTab"]],
                    ["exclude", ["ACE_WaterBottle", "ACE_WaterBottle_Half", "ACE_Canteen", "ACE_Canteen_Half"]]
                ],
                ["Sniper", "", ["sniper"], ["ACE_ATragMX", "ACE_Can_Spirit"]]
            ];
            player setVariable ["acat_roles", "", true];
            player setVariable ["ace_medical_medicClass", 1, true]; // autoRoles is OFF, so still NOT medic
        },
        {
            params ["_t"];
            private _btnNames = ace_arsenal_customRightPanelButtons apply {if (isNil "_x") then {"-"} else {_x select 2}};
            [_t, "buttons", _btnNames] call DEVLOG;
            [_t + " | ACE_fieldDressing allowed", "ACE_fieldDressing" in ace_arsenal_virtualItemsFlat] call acat_test_log;
            [_t + " | ACE_WaterBottle excluded & allowed", "ACE_WaterBottle" in ace_arsenal_virtualItemsFlat] call acat_test_log;
            [_t + " | ACE_surgicalKit blocked (autoRoles off)", !("ACE_surgicalKit" in ace_arsenal_virtualItemsFlat)] call acat_test_log;
            [_t + " | ACE_ATragMX blocked", !("ACE_ATragMX" in ace_arsenal_virtualItemsFlat)] call acat_test_log;
            [_t + " | Medical - Infantry button shown", "Medical - Infantry" in _btnNames] call acat_test_log;
            [_t + " | Medical - Medic button hidden", !("Medical - Medic" in _btnNames)] call acat_test_log;
            [_t + " | Sniper button hidden", !("Sniper" in _btnNames)] call acat_test_log;
            // Verify box refresh keeps blocked items blocked
            [acat_test_box, ["ACE_surgicalKit", "ACE_ATragMX"]] call ace_arsenal_fnc_addVirtualItems;
            [_t + " | refresh keeps ACE_surgicalKit blocked", !("ACE_surgicalKit" in ace_arsenal_virtualItemsFlat)] call acat_test_log;
        }
    ],
    // 3. Medic sees ONLY Medical - Medic (with ALL medical items including ACE_fieldDressing + ACE_surgicalKit), NOT Medical - Infantry
    [
        "CBA single-tab split (medic) + stripOtherButtons=false + hideButtons",
        {
            acat_main_autoRoles = true;
            acat_main_stripOtherButtons = false;
            acat_main_hideButtons = "Tools, $STR_ACE_Medical_Treatment_medicalTab";
            player setVariable ["acat_roles", "sniper", true];
            player setVariable ["ace_medical_medicClass", 1, true];
        },
        {
            params ["_t"];
            private _btnNames = ace_arsenal_customRightPanelButtons apply {if (isNil "_x") then {"-"} else {_x select 2}};
            [_t, "buttons", _btnNames] call DEVLOG;
            [_t + " | ACE_surgicalKit allowed (autoRoles on)", "ACE_surgicalKit" in ace_arsenal_virtualItemsFlat] call acat_test_log;
            [_t + " | ACE_fieldDressing allowed", "ACE_fieldDressing" in ace_arsenal_virtualItemsFlat] call acat_test_log;
            [_t + " | ACE_ATragMX allowed (sniper role)", "ACE_ATragMX" in ace_arsenal_virtualItemsFlat] call acat_test_log;
            [_t + " | Tools button hidden", !("Tools" in _btnNames)] call acat_test_log;
            [_t + " | Medical - Infantry hidden from medic (excludeRoles)", !("Medical - Infantry" in _btnNames)] call acat_test_log;
            [_t + " | Medical - Medic shown to medic", "Medical - Medic" in _btnNames] call acat_test_log;
            private _medIdx = _btnNames find "Medical - Medic";
            private _medItems = if (_medIdx >= 0) then {(ace_arsenal_customRightPanelButtons select _medIdx) select 0} else {[]};
            [_t + " | Medical - Medic contains ACE_fieldDressing", "ACE_fieldDressing" in _medItems] call acat_test_log;
            [_t + " | Medical - Medic contains ACE_surgicalKit", "ACE_surgicalKit" in _medItems] call acat_test_log;
            [_t + " | Medical - Medic excludes ACE_WaterBottle", !("ACE_WaterBottle" in _medItems)] call acat_test_log;
            // With stripOtherButtons=false, ACE_Can_Spirit remains in ACE Field Rations AND Sniper
            private _frIdx = _btnNames find "ACE Field Rations";
            private _frItems = if (_frIdx >= 0) then {(ace_arsenal_customRightPanelButtons select _frIdx) select 0} else {[]};
            [_t + " | ACE_Can_Spirit still in ACE Field Rations", "ACE_Can_Spirit" in _frItems] call acat_test_log;
        }
    ],
    // 4. Eden module with synced unit access (no roles needed)
    [
        "Eden module synced unit",
        {
            acat_main_autoRoles = false;
            acat_main_stripOtherButtons = true;
            acat_main_hideButtons = "";
            acat_main_categories = "";
            player setVariable ["acat_roles", "", true];
            private _grp = createGroup [sideLogic, true];
            acat_test_mod = _grp createUnit ["acat_module_category", [0, 0, 0], [], 0, "NONE"];
            acat_test_mod setVariable ["acat_name", "Synced Gear", true];
            acat_test_mod setVariable ["acat_items", "ACE_Banana, ACE_SpareBarrel", true];
            acat_test_mod synchronizeObjectsAdd [player];
        },
        {
            params ["_t"];
            private _btnNames = ace_arsenal_customRightPanelButtons apply {if (isNil "_x") then {"-"} else {_x select 2}};
            [_t, "buttons", _btnNames] call DEVLOG;
            [_t + " | Synced Gear button shown", "Synced Gear" in _btnNames] call acat_test_log;
            [_t + " | ACE_Banana allowed", "ACE_Banana" in ace_arsenal_virtualItemsFlat] call acat_test_log;
        }
    ],
    // 5. Eden module: unsynced unit with another unit synced is blocked
    [
        "Eden module unsynced blocked",
        {
            acat_test_mod synchronizeObjectsRemove [player];
            private _otherGrp = createGroup [west, true];
            acat_test_dummy = _otherGrp createUnit ["B_Soldier_F", [0, 0, 0], [], 0, "NONE"];
            acat_test_mod synchronizeObjectsAdd [acat_test_dummy];
        },
        {
            params ["_t"];
            private _btnNames = ace_arsenal_customRightPanelButtons apply {if (isNil "_x") then {"-"} else {_x select 2}};
            [_t + " | Synced Gear button hidden", !("Synced Gear" in _btnNames)] call acat_test_log;
            [_t + " | ACE_Banana blocked", !("ACE_Banana" in ace_arsenal_virtualItemsFlat)] call acat_test_log;
            deleteVehicle acat_test_dummy;
        }
    ],
    // 6. Dynamic roleRules matching squad callsign with Unicode diacritics (@Tábor -> crew)
    [
        "Role rules (@squad Unicode match)",
        {
            if (!isNil "acat_test_mod" && {!isNull acat_test_mod}) then {deleteVehicle acat_test_mod};
            acat_main_autoRoles = false;
            acat_main_roleRules = str [["@tábor", ["crew"]], ["velitel", "sl"]];
            acat_main_categories = str [["Crew Gear", "", ["crew"], ["ToolKit", "ACE_Banana"]]];
            player setVariable ["acat_roles", "", true];
            group player setGroupId ["Tábor"];
        },
        {
            params ["_t"];
            private _roles = [player] call acat_main_fnc_getRoles;
            [_t + " | crew role granted from @Tábor", "crew" in _roles] call acat_test_log;
            [_t + " | ACE_Banana allowed via roleRules", "ACE_Banana" in ace_arsenal_virtualItemsFlat] call acat_test_log;
        }
    ]
]] call acat_test_runCase;
