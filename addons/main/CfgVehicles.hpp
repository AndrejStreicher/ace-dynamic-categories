class CfgFactionClasses {
    class NO_CATEGORY;
    class acat_modules: NO_CATEGORY {
        displayName = "$STR_acat_main_Category";
    };
};

class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class AttributesBase {
            class Edit;
            class Checkbox;
            class ModuleDescription;
        };
        class ModuleDescription;
    };

    class acat_module_category: Module_F {
        scope = 2;
        scopeCurator = 0;
        displayName = "$STR_acat_main_Module_Category";
        icon = "\z\ace\addons\arsenal\data\iconCustom.paa";
        category = "acat_modules";
        function = "";
        isGlobal = 0;
        isTriggerActivated = 0;
        isDisposable = 0;
        is3DEN = 0;

        class Attributes: AttributesBase {
            class CategoryId: Edit {
                property = "acat_module_category_id";
                displayName = "$STR_acat_main_Module_Id";
                tooltip = "$STR_acat_main_Module_Id_Tooltip";
                expression = "_this setVariable ['acat_id', _value, true];";
                defaultValue = "''";
            };
            class Enabled: Checkbox {
                property = "acat_module_category_enabled";
                displayName = "$STR_acat_main_Setting_CategoryEnabled";
                tooltip = "$STR_acat_main_Setting_CategoryEnabled_Tooltip";
                expression = "_this setVariable ['acat_enabled', _value, true];";
                defaultValue = "true";
            };
            class Name: Edit {
                property = "acat_module_category_name";
                displayName = "$STR_acat_main_Module_Name";
                tooltip = "$STR_acat_main_Module_Name_Tooltip";
                expression = "_this setVariable ['acat_name', _value, true];";
                defaultValue = "''";
            };
            class Icon: Edit {
                property = "acat_module_category_icon";
                displayName = "$STR_acat_main_Module_Icon";
                tooltip = "$STR_acat_main_Module_Icon_Tooltip";
                expression = "_this setVariable ['acat_icon', _value, true];";
                defaultValue = "''";
            };
            class Roles: Edit {
                property = "acat_module_category_roles";
                displayName = "$STR_acat_main_Setting_Roles";
                tooltip = "$STR_acat_main_Module_Roles_Tooltip";
                expression = "_this setVariable ['acat_roles', _value, true];";
                defaultValue = "''";
            };
            class ExcludeRoles: Edit {
                property = "acat_module_category_excludeRoles";
                displayName = "$STR_acat_main_Module_ExcludeRoles";
                tooltip = "$STR_acat_main_Module_ExcludeRoles_Tooltip";
                expression = "_this setVariable ['acat_excludeRoles', _value, true];";
                defaultValue = "''";
            };
            class Items: Edit {
                property = "acat_module_category_items";
                control = "EditMulti5";
                displayName = "$STR_acat_main_Module_Items";
                tooltip = "$STR_acat_main_Module_Items_Tooltip";
                expression = "_this setVariable ['acat_items', _value, true];";
                defaultValue = "''";
            };
            class FromButtons: Edit {
                property = "acat_module_category_fromButtons";
                displayName = "$STR_acat_main_Module_FromButtons";
                tooltip = "$STR_acat_main_Module_FromButtons_Tooltip";
                expression = "_this setVariable ['acat_fromButtons', _value, true];";
                defaultValue = "''";
            };
            class OnlyUnclaimed: Checkbox {
                property = "acat_module_category_onlyUnclaimed";
                displayName = "$STR_acat_main_Module_OnlyUnclaimed";
                tooltip = "$STR_acat_main_Module_OnlyUnclaimed_Tooltip";
                expression = "_this setVariable ['acat_onlyUnclaimed', _value, true];";
                defaultValue = "false";
            };
            class Exclude: Edit {
                property = "acat_module_category_exclude";
                control = "EditMulti3";
                displayName = "$STR_acat_main_Module_Exclude";
                tooltip = "$STR_acat_main_Module_Exclude_Tooltip";
                expression = "_this setVariable ['acat_exclude', _value, true];";
                defaultValue = "''";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = "$STR_acat_main_Module_Category_Description";
            sync[] = {"AnyPerson"};
        };
    };
};
