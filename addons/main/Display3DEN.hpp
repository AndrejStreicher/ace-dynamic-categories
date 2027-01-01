class ctrlMenuStrip;

class Display3DEN {
    class Controls {
        class MenuStrip: ctrlMenuStrip {
            class Items {
                class Tools {
                    items[] += {"acat_main_exportItems"};
                };
                class acat_main_exportItems {
                    text = "$STR_acat_main_Menu_ExportItems";
                    picture = "\z\ace\addons\arsenal\data\iconCustom.paa";
                    action = "call acat_main_fnc_exportItems";
                };
            };
        };
    };
};
