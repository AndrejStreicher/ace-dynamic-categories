/*
 * Gives ACE Arsenal its own category buttons back.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 */
acat_main_blocked = [];

if (!isNil "acat_main_originalButtons") then {
    ace_arsenal_customRightPanelButtons = acat_main_originalButtons;
    acat_main_originalButtons = nil;
};
