# ACE Dynamic Categories

Splits ACE Arsenal items into categories that only players with the right role can see and take.

Requires CBA_A3 and ACE3. KAT items are supported but KAT is not required. Must run on the server and all clients.

## Categories

| Category | Who sees it | Default items |
| --- | --- | --- |
| Medical - Infantry | Everyone | KM1 items, plus what infantry carries for the medic (16g IV, 500 ml O- blood, King LT) |
| Medical - Medic | `medic` | Everything else ACE counts as medical |
| Engineer | `engineer`, `eod` | Mine detectors, defusal kit, wirecutter, mines |
| Logistics | `logistics` | None yet |
| Squad leader | `sl` | None yet |
| Custom 1, Custom 2 | `custom1`, `custom2` | None yet |

A category without available items has no button. Defaults are in `addons/main/ACAT_Categories.hpp`.

## Roles

A unit can have several roles.

- **Automatic:** `medic`, `doctor`, `engineer` and `eod`, from the unit's ACE or Arma training. So a medic slot needs no setup.
- **Eden:** unit attributes > *ACE Dynamic Categories* > *Arsenal roles*, for example `sl, logistics`.
- **Script:** `_unit setVariable ["acat_roles", "sl, logistics", true];`

Role names are free text: any name works if it is also in a category's *Roles* setting.

## Settings

Addon Options > *ACE Dynamic Categories*, decided by the server. Per category: enabled, name, roles, items to add, items to remove.
*Hide ACE Medical* and *Hide ACE Field Rations* remove ACE's own buttons (off by default). Their items that are in no category move to Misc and stay available to everyone.
Changes to settings and roles apply the next time an arsenal is opened.

- Items are class names separated by commas. A pasted SQF array works too.
- An item in several categories is available to anyone who sees at least one of them.
- To move a medical item from infantry to medics, remove it from *Medical - Infantry*.
- Class names that do not exist are reported in the `.rpt` with `[ACAT]`.

## Good to know

- Blocked items are also taken out of saved, shared, default and imported loadouts.
- Blocked items a player already carries stay visible, but can only be removed.
- Only ACE Arsenal is filtered. Items can still be taken from crates, bodies and other players.
- ACE shows only misc. items under category buttons. Weapons, mines and clothing can be restricted, but stay in their usual tabs.
- ACE has 10 category buttons in total, shared with other mods. Without a free one, the items are under Misc.
- The arsenal inside the Eden editor is not filtered.

## Development

`hemtt check`, `hemtt build`. `dev/acat_test.VR` is a test mission, `dev/check.sqf` an automatic check for it.
