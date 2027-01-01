// Buttons appear in this order. Another addon can add its own classes here.
//   name, icon   Button tooltip and picture
//   roles[]      Who sees the category and may take its items, empty = everyone
//   items[]      Weapons, magazines, gear... Classes that do not exist are ignored
//   otherMedical 1 = also everything ACE counts as medical that no other category lists,
//                except the classes in otherMedicalExcept[]
// Name, roles and items can be changed in the CBA settings.
class ACAT_Categories {
    class medicalInfantry { // KM1
        name = "$STR_acat_main_Category_MedicalInfantry";
        icon = "\A3\ui_f\data\igui\cfg\actions\heal_ca.paa";
        roles[] = {};
        items[] = {
            "ACE_fieldDressing",
            "ACE_packingBandage",
            "ACE_elasticBandage",
            "ACE_quikclot",
            "ACE_tourniquet",
            "ACE_splint",
            "ACE_morphine",
            "ACE_epinephrine",
            "ACE_painkillers",
            "ACE_painkillers_Item",
            "ACE_bodyBag",
            "ACE_bodyBag_blue",
            "ACE_bodyBag_white",
            "FirstAidKit",
            "kat_IFAK",
            "kat_AFAK",
            "kat_chestSeal",
            "kat_guedel",
            "kat_suction",
            "kat_Painkiller",
            "kat_Caffeine",
            "kat_handWarmer",
            "kat_eyecovers",
            "KAT_Eyewasher",
            // Protection against gas
            "kat_atnaa",
            "kat_decon_kit",
            // Carried by infantry so that a medic can use them on the carrier (clan rifleman loadout)
            "kat_IV_16",
            "kat_bloodIV_O_N_500",
            "kat_larynx"
        };
    };
    class medicalMedic { // KM2
        name = "$STR_acat_main_Category_MedicalMedic";
        icon = "\z\ace\addons\medical_gui\data\categories\advanced_treatment.paa";
        roles[] = {"medic"};
        items[] = {};
        otherMedical = 1;
        // KAT washes eyes with water, so ACE counts these as medical
        otherMedicalExcept[] = {"ACE_WaterBottle", "ACE_WaterBottle_Half", "ACE_Canteen", "ACE_Canteen_Half"};
    };
    class engineer {
        name = "$STR_acat_main_Category_Engineer";
        icon = "\z\ace\addons\explosives\UI\Defuse_ca.paa";
        roles[] = {"engineer", "eod"};
        items[] = {
            "MineDetector",
            "ACE_VMH3",
            "ACE_VMM3",
            "ACE_DefusalKit",
            "ACE_wirecutter",
            "ATMine_Range_Mag",
            "APERSMine_Range_Mag",
            "APERSBoundingMine_Range_Mag",
            "APERSTripMine_Wire_Mag",
            "APERSMineDispenser_Mag",
            "ACE_APERSMine_ToePopper_Mag",
            "ClaymoreDirectionalMine_Remote_Mag",
            "SLAMDirectionalMine_Wire_Mag"
        };
    };
    // The categories below have no items until some are added in the settings
    class logistics {
        name = "$STR_acat_main_Category_Logistics";
        icon = "\z\ace\addons\cargo\UI\Icon_Module_Cargo_ca.paa";
        roles[] = {"logistics"};
        items[] = {};
    };
    class squadLeader {
        name = "$STR_acat_main_Category_SquadLeader";
        icon = "\z\ace\addons\arsenal\data\iconCustom.paa";
        roles[] = {"sl"};
        items[] = {};
    };
    class custom1 {
        name = "$STR_acat_main_Category_Custom1";
        icon = "\z\ace\addons\arsenal\data\iconCustom.paa";
        roles[] = {"custom1"};
        items[] = {};
    };
    class custom2 {
        name = "$STR_acat_main_Category_Custom2";
        icon = "\z\ace\addons\arsenal\data\iconCustom.paa";
        roles[] = {"custom2"};
        items[] = {};
    };
};
