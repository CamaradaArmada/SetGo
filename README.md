# SetGo!

Quick setup for the Blizzard UI, made for World of Warcraft Forever.

SetGo! keeps your setup in **profiles** you can put on any character with
two clicks:

- an **Edit Mode layout**, kept inside the profile (each character gets one
  SetGo! layout of its own, so your account's layout slots are left alone),
  the action bars it shows and the UI elements it switches on (cooldown
  manager, resource display, damage meter, swing timer);
- which **modules** it switches off;
- your **character settings**, either **Global** (one set shared by every
  profile that uses it) or the profile's own;
- its own **keybinds** and **bar slots**. Changes you make in the game are
  saved into the profile. Action bars are kept per character and
  specialization.

The modules' options and the UI Tweaks are kept for each Edit Mode layout.

Profiles can be exported as text and imported on another account (layout,
and what it shows; settings, keybinds and bar slots stay with you).
A guide makes the first profile, from scratch or from one of the presets
that come with SetGo!, and a short tour shows what each part does.

The **Quick Menu** opens from the minimap button: profiles, equipment sets,
nameplates, NPC names and volume.

## Modules

Each module is a separate addon folder. They are switched on and off inside
SetGo!, not in the game's addon list.

| Module | What it does |
| --- | --- |
| **Fetch!** | A bar of up to 12 buttons, each with a six slot flyout for spells, items and macros. It can sit right on top of the bag bar. |
| **Speak!** | A cleaner chat in the style of the new interface: Blizzard fonts, fading tabs and one settings button. |
| **Hide!** | Hides Blizzard frames like a macro: always, or only when (or except when) you are in combat, mounted, holding a key and more. |
| **BlessYou!** | One button for your buffs: what you're missing, what your group is missing, and a buff back for whoever buffs you. |
| **Switch!** | Loadouts: one click changes your talent spec, your equipment set and your SetGo! profile, or only the ones you choose. |

## Install

Copy the folder `SetGo` and the `SetGo_*` modules you want into the
game's `Interface\AddOns` folder. `SetGo` is required; the
modules are optional.

## Development

`tests/` holds the tests (`tests/run.sh`); it is not part of the addon and
never goes into the AddOns folder or a release.

## Languages

English and Portuguese.

## License

MIT. The bundled libraries keep their own licenses.
