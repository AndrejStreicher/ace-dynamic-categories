class Cfg3DEN {
    class Object {
        class AttributeCategories {
            class acat_attributes {
                displayName = "$STR_acat_main_Category";
                collapsed = 0;
                class Attributes {
                    class acat_roles {
                        displayName = "$STR_acat_main_Attribute_Roles";
                        tooltip = "$STR_acat_main_Attribute_Roles_Tooltip";
                        property = "acat_roles";
                        control = "Edit";
                        expression = "if (_value != '') then {_this setVariable ['acat_roles', _value, true]}";
                        defaultValue = "''";
                        condition = "objectBrain";
                        typeName = "STRING";
                    };
                };
            };
        };
    };
};
