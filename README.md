# ACE Dynamic Categories

Dynamically splits ACE Arsenal items into custom categories that only players with matching roles (or synced Eden modules) can see and take. Ships with **no hardcoded categories or item lists**.

Requires CBA_A3 and ACE3. Must run on the server and all clients.

## Defining categories

Categories can be defined in any combination of the sources below. Later sources with the same `id` override earlier ones:

1. **Addon config** (`configFile >> "ACAT_Categories"` — optional 3rd-party addons)
2. **Mission `description.ext`** (`missionConfigFile >> "ACAT_Categories"`)
3. **Eden Editor modules** (*Modules → ACE Dynamic Categories → Dynamic Arsenal Category*)
4. **CBA setting** (*Addon Options → ACE Dynamic Categories → Categories* / `cba_settings.sqf`)

### 1. CBA Addon Options / `cba_settings.sqf`

Set `acat_main_categories` to an SQF simple array (`parseSimpleArray`). Two entry formats are supported (and can be mixed):

**Compact positional:** `[name, icon, roles, items]` (optional 5th element: `exclude`)

```sqf
force acat_main_categories = "[
    ['Medical - Infantry', '\A3\ui_f\data\igui\cfg\actions\heal_ca.paa', [], ['ACE_fieldDressing', 'ACE_tourniquet', 'ACE_morphine']],
    ['Sniper', '', ['sniper'], ['ACE_ATragMX', 'ACE_Kestrel4500', 'ACE_RangeCard']]
]";
```

**Key-value pairs** (full options, supports partial overrides of existing `id`s):

```sqf
force acat_main_categories = "[
    [
        ['id', 'medical_infantry'],
        ['name', 'Medical - Infantry'],
        ['icon', '\A3\ui_f\data\igui\cfg\actions\heal_ca.paa'],
        ['roles', []],
        ['excludeRoles', ['medic']],
        ['items', ['ACE_fieldDressing', 'ACE_tourniquet', 'ACE_morphine']]
    ],
    [
        ['id', 'medical_medic'],
        ['name', 'Medical - Medic'],
        ['icon', '\z\ace\addons\medical_gui\data\categories\advanced_treatment.paa'],
        ['roles', ['medic']],
        ['fromButtons', ['$STR_ACE_Medical_Treatment_medicalTab']],
        ['exclude', ['ACE_WaterBottle', 'ACE_WaterBottle_Half', 'ACE_Canteen', 'ACE_Canteen_Half']],
        ['enabled', true]
    ]
]";
```

- Leave `icon` empty (`""`) for the default ACE custom icon.
- `roles`, `excludeRoles`, and `items` accept arrays or comma-separated strings. Empty `roles` = visible to everyone except `excludeRoles`.
- `fromButtons` pulls all items from matching existing ACE/mod buttons (by display name or `$STR_...` localization key). Add `['onlyUnclaimed', true]` to skip items already explicitly listed in another enabled category.

### Category Builder GUI (`tools/category-builder.html`)

To visually browse all items from your loaded modlist (grouped by mod) and build `acat_main_categories` without writing SQF arrays by hand:

1. Launch Arma 3 with your modlist and open **Eden Editor**.
2. Click **Tools → ACE Dynamic Categories: Export Modlist Items (JSON)** (or run `call acat_main_fnc_exportItems;` in the debug console). This copies all ACE Arsenal items, their mod names, item types, and existing ACE/mod right-panel buttons to your clipboard as JSON.
3. Open [tools/category-builder.html](tools/category-builder.html) in any browser and click **Load Modlist Export** (paste clipboard or drop a `.json` file).
4. Create/edit categories (roles, `excludeRoles`, `fromButtons`, `onlyUnclaimed`, `exclude`, `enabled`, icon, optional ID), assign items, and copy the generated single-line CBA Addon Options string, formatted `cba_settings.sqf`, or `description.ext` block. You can also import an existing `acat_main_categories` string to edit it.

### 2. Eden Editor Modules

Place **Modules → ACE Dynamic Categories → Dynamic Arsenal Category** in Eden (place as many as you want):

- Configure *Name*, *Icon*, *Roles*, *Exclude roles*, *Items*, *From buttons*, *Only unclaimed from buttons*, *Exclude*, and optional *Category ID*.
- Optionally **sync units** directly to the module: synced units gain access without needing a role name. If *Roles* is empty and units are synced, only synced units see that category.

### 3. Mission `description.ext`

```cpp
class ACAT_Categories {
    class recon {
        name = "Recon";
        icon = "\A3\ui_f\data\igui\cfg\actions\ico_ON_ca.paa";
        roles[] = {"recon", "spotter"};
        excludeRoles[] = {};
        items[] = {"ACE_ATragMX", "ACE_Kestrel4500", "ACE_RangeCard"};
        // Optional:
        // fromButtons[] = {"Tools"};
        // onlyUnclaimed = 0;
        // exclude[] = {"ToolKit"};
        // enabled = 1;
    };
};
```

## Roles

A unit can have any number of free-text roles (case-insensitive):

- **Eden:** Unit Attributes → *ACE Dynamic Categories* → *Arsenal roles* (e.g. `sl, logistics`).
- **Script:** `_unit setVariable ["acat_roles", "sl, logistics", true];` (arrays work too).
- **Module sync:** Syncing a unit to a *Dynamic Arsenal Category* module grants access directly.
- **Optional auto-roles:** Enable *Roles from training* (`acat_main_autoRoles`, off by default) to automatically grant `medic`, `doctor`, `engineer`, and `eod` from ACE/Arma traits.
- **Optional lobby slot-name rules:** Set *Role rules from slot name* (`acat_main_roleRules`) to map keywords from the unit's lobby `roleDescription` (part before `@`) or squad callsign (patterns starting with `@`) to ACAT roles, case-insensitive with full Unicode support:

```sqf
force acat_main_roleRules = "[
    [['velitel družstva', 'velitel týmu', 'zástupce velitele'], ['sl']],
    ['zdravotník', ['medic']],
    [['at specialista', 'at asistent'], ['at']],
    ['aa specialista', ['aa']],
    ['ostrostřelec', ['sniper']],
    [['kulometčík', 'mg asistent'], ['mg']],
    ['granátometčík', ['gl']],
    ['pilot', ['pilot']],
    ['logistika', ['logistics']],
    [['velitel vozidla', 'řidič'], ['crew']],
    ['@tábor', ['crew']]
]";
```

Roles and synced modules are preserved across player respawns.

## Settings

*Addon Options → ACE Dynamic Categories* (all server-enforced, applied on next arsenal open):

| Setting | Default | Purpose |
| --- | --- | --- |
| Enable categories | `true` | Master toggle |
| Roles from training | `false` | Auto-grant `medic`, `doctor`, `engineer`, `eod` from ACE/Arma traits |
| Role rules from slot name | `""` | SQF array `[[pattern(s), role(s)], ...]` matched against lobby `roleDescription` (or `@Group` against squad name) |
| Remove items from other buttons | `true` | Strip categorized items from existing ACE/mod buttons; turn off to show in both |
| Hide ACE/mod buttons | `""` | Comma-separated button display names or `$STR_` keys to hide (e.g. `Medical Items, ACE Field Rations`) |
| Categories | `""` | Dynamic category definitions (SQF simple array) |

## Good to know

- With no categories configured, ACE Arsenal behaves completely unchanged.
- An item in multiple categories is available if the player sees at least one of them.
- Blocked items are stripped from saved, shared, default, and imported loadouts. Already-carried blocked items can only be removed.
- ACE shows only misc items and goggles under custom category buttons. Weapons, mines, and gear can still be restricted, and stay in their normal tabs.
- ACE has 10 right-panel custom button slots shared across mods; overflow items remain role-filtered under Misc.
- Nonexistent item classnames and invalid `acat_main_categories` syntax are logged to `.rpt` with `[ACAT]`.
- The arsenal inside the Eden editor is not filtered.

## Development

`hemtt check`, `hemtt build`. `dev/acat_test.VR` is a test mission, `dev/check.sqf` runs automated live checks against it.
