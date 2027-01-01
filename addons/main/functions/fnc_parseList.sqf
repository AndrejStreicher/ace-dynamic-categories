/*
 * Splits a list typed into a setting, attribute, or config. Accepts a string or an array.
 *
 * Arguments:
 * 0: List <STRING or ARRAY>
 * 1: Preserve spaces inside entries (e.g. button display names) <BOOL> (default: false)
 *
 * Return Value:
 * Entries <ARRAY of STRINGs>
 */
params [["_input", ""], ["_allowSpaces", false]];

if (_input isEqualType []) exitWith {
    (_input select {_x isEqualType ""} apply {trim _x}) select {_x != ""}
};
if !(_input isEqualType "") exitWith {[]};

if (_allowSpaces) exitWith {
    ((_input splitString ("," + ";" + toString [10, 13])) apply {
        trim ((_x splitString "[]'""") joinString "")
    }) select {_x != ""}
};

_input splitString (",;'""[] " + toString [9, 10, 13])
