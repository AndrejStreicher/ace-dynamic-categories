// Hot reload, only active with -filePatching. Arma locks loose files it has read, so
// ARMA/tools/arma-dev publishes every edit under a new number:
//   live\<n>\<path>  the changed scripts
//   live\<n>.sqf     list of their paths, written last
// A mission restart replays all of them, as the original files may be outdated.
//
acat_main_devNumber = 0;
diag_log text format ["[acat] Hot reload available: %1", fileExists "\x\acat\live\0.sqf"];

[{
    private _list = format ["\x\acat\live\%1.sqf", acat_main_devNumber];
    if (!fileExists _list) exitWith {};

    private _paths = parseSimpleArray loadFile _list;
    private _folder = format ["\x\acat\live\%1\", acat_main_devNumber];
    acat_main_devNumber = acat_main_devNumber + 1;

    // Code to run once, sent by `arma-dev.sh query`; after the edits of the same batch
    private _queries = _paths select {"__query" in _x};
    private _edits = _paths - _queries;
    {
        private _parts = _x splitString "\";
        private _file = _parts select -1;
        if ((_file select [0, 4]) == "fnc_") then {
            private _name = format ["acat_%1_%2", _parts select 1, _file select [0, count _file - 4]];
            missionNamespace setVariable [_name, compile preprocessFileLineNumbers (_folder + _x)];
        } else {
            systemChat format ["[acat] Restart needed for %1", _file];
        };
    } forEach _edits;

    if (_edits isNotEqualTo []) then {
        // Here: delete what the old code created and create it again, so an edit is visible at once
        private _message = format ["[acat] Reloaded: %1", _edits joinString ", "];
        systemChat _message;
        diag_log text _message;
    };
    {call compile preprocessFileLineNumbers (_folder + _x)} forEach _queries;
}, 0.5] call CBA_fnc_addPerFrameHandler;
