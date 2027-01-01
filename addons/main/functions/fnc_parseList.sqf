/*
 * Splits a list typed into a setting or attribute. Also accepts a pasted SQF array.
 *
 * Arguments:
 * 0: List <STRING>
 *
 * Return Value:
 * Entries <ARRAY of STRINGs>
 */
params ["_text"];

_text splitString (",;'""[] " + toString [9, 10, 13])
