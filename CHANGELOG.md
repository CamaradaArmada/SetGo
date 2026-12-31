# Changelog

## 1.8.0

Switch! (build 5), new in the package
- Loadouts: a spec, one of the game's equipment sets and a SetGo! profile,
  or only some of them, kept per character (SetGoLoadoutsDB). Used from the
  Quick Menu or the module's page. The spec goes first, then the equipment,
  then the profile, which asks. All of it is checked before anything changes,
  and what combat interrupts goes on after it.
- Another piece of equipment put on by hand: asks whether to save it to the
  set of the loadout in use (can be switched off).

SetGo! (build 89)
- Version and changelog only.

Tests
- Switch! is loaded and run: a loadout in full, combat, a set that is gone,
  and saving the equipment.

## 1.7.0

SetGo! (build 88)
- Edit Mode menu (EditMenu.lua): a round SetGo! button on the Edit Mode
  window opens a window with the modules and the UI Tweaks, drawn by the
  same code as their pages. Also without Edit Mode (ns.OpenModules, from the
  minimap button's menu and the Quick Menu). Overlay: how see-through the
  boxes over the windows are.
- Options per Edit Mode layout (LayoutOptions.lua): those of Fetch!, Hide!,
  Speak! and BlessYou!, and all the UI Tweaks, once the account's. Every
  layout starts from what there was; a new one from the one in use. They go
  with a profile's layout. Speak!'s chat text size and settings button stay
  the account's (they need a reload).
- EditBoxes.lua and LibEditMode (bundled): boxes to drag in Edit Mode for
  SetGo!'s own bars, which snap and have their options there.
- UI Tweaks: the XP bar and the game menu are bars of SetGo!'s own, with
  Blizzard's out of sight meanwhile. The menu's clicks pass on to Blizzard's
  buttons (secure). New: Toasts (Tweaks\Toasts.lua); damage meter Fade Out,
  Stretch Handle, Growth Direction and Order.
- Database version 9: keybinds and bar slots are always the profile's own.
  A profile that used the shared keys gets a copy of them; bars kept from
  before a profile was Global are set aside (skillsOld).
- Modules: the account's switch, and the profile's own (modulesOff). Profiles
  no longer keep the modules' options.
- Quick Menu: opens in combat, with what the game locks greyed out; lists for
  the profile, the equipment set and the modules' own; a plus for the other
  addons' buttons. Quiet! is gone: a character that had it on gets its
  channels back at login.
- The settings and the backups are in the game's Options, under AddOns.
- Up to six favorites; a character without a profile starts with the first.
- New introduction: the minimap button, then the Quick Menu's icons.
- Fixes: a profile's keys that a reload got ahead of go on after it
  (pendingKeys); the shared quests' glow no longer blinks on a redraw.

Look!
- Removed from the package; its options are cleaned from the profiles.

BlessYou! (build 4)
- Its windows are moved in Edit Mode (Positions.lua, LibEditMode).
- New reminders: tracking skills, weapon oils, and Righteous Fury with the
  tank role. One reminder for all the class's buffs. The page has the list
  of classes to buff.
- The party window is gone: a party member's buff is in the right click menu
  of their unit frame.
- The macro is not rewritten while Blizzard's macro window is open, as that
  lost what was being typed there.

Fetch! (build 9)
- Combat wheel: a button's key opens the wheel at once, in combat too, run by
  the game's secure code. Show after (ms) keeps a quick tap from flashing it.
- The flyout style is on Fetch!'s page; the direction is automatic, away from
  the nearer edge of the screen.

Speak! (build 45)
- Expanded chat (Expand.lua), in place of the Chat Board: the chat's tabs,
  the player's own, whispers and friends online, with a window for the
  pinned tabs.

Hide! (build 28)
- Knows SetGo!'s own XP bar and game menu.

Tests: updated for version 9, the options per layout and the new introduction.

## 1.6.0

SetGo! (build 87)
- Tweaks.lua split into Tweaks\Core.lua (shared: ns.TW, strings, store) and
  one file per tweak: Sparkles, Bars, XP, Tracking, Bags, QuestFilter,
  Tracker, Buffs, DamageMeter, MicroMenu, Page.
- UI Tweaks, Micro Menu (new, Tweaks\MicroMenu.lua): Default, Simplified
  (no frame or background), Minimal Monochrome and Minimal Colored (the
  gamepad menu's icons instead of the buttons' art), Spacing and Fade
  Icons. Kept per Edit Mode layout.
- Applying a profile: its keybinds go on in the next frame
  (ns.ApplyKeysLater), after combat if in it; the last one asked for wins.
  KeysDiff returns what it read so ApplyKeys doesn't read it again. Fixes the
  game freezing past its time limit.
- The window: UI Tweaks and Settings are text buttons; a Back button on UI
  Tweaks, settings and backups returns to the page they were opened from.
  The page goes down to the bottom when there are no bottom buttons.
- NEW_FEATURES: dmreset no longer new.

BlessYou! (build 3)
- Minimized reminders: a right-click dismiss goes onto a small round button
  (SetGoBlessMinimized, Ctrl + drag, db.miniPos) with the count; a click
  brings back the first one. One leaves the list once it's no longer
  dismissed.
- Refresh: with nothing missing, the button and the macro refresh a buff on
  the mouseover, target or player (a paladin's own blessing on them first,
  else their priority); errors (nothing to buff, dead, out of range) show in
  UIErrorsFrame.

Fetch! (build 8)
- Wheel: letting go after a slot was used (keys 1 to 6 or a click) uses
  nothing.

Look! (build 6)
- Shoulder camera: CameraKeepCharacterCentered and
  CameraReduceUnexpectedMovement are off while active and put back after.

Hide! (build 27), Speak! (build 44): version only.

## 1.5.0

SetGo! (build 86)
- Interface Tweaks are the account's: one set for every profile and
  character (SetGoDB.tweakAll), no longer one per profile. Two of them go
  with the Edit Mode layout in use instead (SetGoDB.tweakLayouts): which
  bars have art, and the XP bar's width. A layout without its own reads the
  template and gets its own copy the first time one changes. Migrated once
  from SetGoDB.tweaks: the profile in use gives both. A deleted profile no
  longer takes tweaks with it, and a new profile no longer copies them.
- Interface Tweaks moved out of the profile window onto a wrench button left
  of the gear, with Blizzard's "New" beside it while a new tweak is unseen.
  Its page draws each part in a bronze-edged box (UI.lua's Boxes, shared
  with the settings page).
- Profile window tabs: Layout, Modules and Addons (the other addons). Modules
  hides when SetGo!'s settings switch all modules off, Addons when there are
  no other addons. The first profile guide has a step for the new tab.
- Interface Tweaks, Minimap buttons (new, MinimapButtons.lua): gathers the
  other addons' minimap buttons in the Quick Menu, under its shortcuts. None,
  All, or one box per button; what isn't kept on the minimap is gathered, so
  buttons from addons added later are gathered too. LibDBIcon buttons are
  hidden on the minimap and drawn again from their data object; other
  buttons are moved and put back when let go. Blizzard's buttons and
  SetGo!'s own are never taken. Out of combat only.
- Quick Menu: SetGo!, Cooldown Manager, Quick Keybind Mode and Click Casting
  are a row of icons at the top (atlases, else icons), names in the
  tooltips. Blizzard's windows are only loaded when clicked.
- Quest filter: a Both choice (completed and not), which keeps the zone.
- Notes on the pages are an "i" at the end of their row, shown with the
  mouse over it; the "i" button shows its text on mouse over too.
- Skills: modules with slots of their own (GetContents / SetContents in
  SetGo.RegisterModule) are kept with a profile's bars, per character,
  profile and talent group (mods[module key]), counted in the bars' diff and
  put back with them. A module not loaded keeps what it had. Modules call
  SetGo.ModuleContentsChanged when their slots change.
- Applying a profile: a module option marked `.reload` counts as a change
  that reloads, and the module doesn't ask for its own reload then
  (ns.applyingModules).
- New marks: qshare, qshared and board (1.3.0) are no longer marked new.
- Changelog tab: 1.5.0.

Fetch! (build 7)
- Flyout style (Edit Mode): Line or Wheel, kept per layout and in profiles.
  The wheel opens around the mouse; the button's action is a bigger slot in
  the middle (fly.center; a drop on it changes the button) and the filled
  slots go above it in a half moon. Opened with a held key, the mouse picks:
  pointing at a slot lights its ring and letting go of the key uses it
  (through the main button, for that one click). A right click, or an action
  on the cursor, opens the line instead. Round slots: the gamepad's ring
  atlases and a round mask, tunable by hand (SetGoFetchNS.wheelArt).
- The buttons' contents are kept with SetGo!'s profiles (GetContents /
  SetContents, flat: button * 10 and button * 10 + slot).
- Mounts: a mount dragged from the journal is kept as its summon spell and
  cast by name through a macro, since the spell ID doesn't cast from a
  button.
- Fix: a mouse press that may become a drag (bars unlocked, or the pick up
  key held) acts on release, and a drop holds off the click that follows, so
  picking up or dropping a potion no longer drinks it.

BlessYou! (build 2)
- The macro has a hidden button of its own (SetGoBlessMacro) that picks the
  buff at the click, out of combat: the player under the mouse first, then
  every buff of yours whatever its reminder mode; nothing dismissed, no
  stones or flasks. In combat it casts what was picked last. It acts on the
  release only, so "cast on key down" can't fire it twice. "Show reminders
  for" is the button's only: the macro buffs anyone.
- Short buff names ("Blessing of Kings" as "BoK").

Speak! (build 44)
- Chat text size: one size for every chat window's messages, or Each window
  (Blizzard's own). Set on the windows only, not in Blizzard's chat
  settings. Changing it asks for a reload; a profile reloads by itself.

Hide!, Look!: only the version.

Tests: the form's tabs (Layout, Modules, Addons) and MinimapButtons.lua in
the load list.

## 1.4.0

SetGo! (build 85)
- BlessYou!: a new module, in the module list, on the Addons tab and in the
  minimap button's Modules menu (Data.lua, MOD_BLESS, MOD_BLESS_DESC,
  MOD_BLESS_SHORT).
- Minimap button menu: the modules that are switched on can add a shortcut
  to their own window (a new `shortcut` field in SetGo.RegisterModule),
  listed above Modules. BlessYou!'s buff menu is the first one.
- Quick Menu: three buttons that open Blizzard's own windows: Cooldown
  Manager settings, Click Casting and Quick Keybind Mode. Each one shows
  only when the client has that window, loads it the first time, and does
  nothing in combat.
- Share tracked quests, one at a time: the next quest goes once everyone who
  lacked it has answered (read from the game's own system messages:
  accepted, declined, busy, already has it, can't take it) or after 10
  seconds, instead of one a second. Busy: that quest is tried again at the
  end, once. In combat the next one waits for combat to end. While it
  shares, the button spins (still and grey while paused), its tooltip shows
  the quest (n of total) and each member's answer, and a click stops it.
- Interface Tweaks, Damage Meter Reset Button: a button next to the damage
  meter's session menu that clears every session (current and overall),
  through the game's C_DamageMeter.ResetAllCombatSessions. It is placed when
  Blizzard_DamageMeter loads, and marked new with Blizzard's blue dot
  (Changelog.lua: dmreset).
- New marks: the features of 1.2.0 (the Tracker, the Hidden Buffs Icon, the
  settings page and Hide!'s "In an instance") are no longer marked new.
- Changelog tab: 1.4.0.

BlessYou! (build 1)
- New module: one secure button with the next buff to cast. Your own buffs
  first, then your group's, then a buff back for whoever buffed you. Left
  click casts it. Shift + right click dismisses it until you enter an
  instance or reload, or until that buff is on that person and wears off
  again. Ctrl + drag moves it (it snaps to the middle of the screen). In
  combat it hides, because its attributes can't change then.
- Group buffs: the group version (Gift of the Wild, Prayer of Fortitude and
  the like) when 3 or more in one party need it and you have the reagent; a
  greater blessing when 2 or more of one class need the same blessing and
  you have a Symbol of Kings. Spell ranks are picked by the target's level.
- Buff back: someone outside your group who gives you a buff of 5 minutes or
  more is offered one of yours for the next 10 minutes, cast with a macro
  (/targetexact). Who buffed you comes from the combat log when the client
  allows it, else from the aura's caster.
- Party menu: a small window with your party and the buff each one gets.
  Right click a buff to change it for as long as you're in that party. It
  can open by itself when you join a party, and from the minimap button's
  menu (SetGo!'s new module shortcut).
- Paladins: blessing priority per kind of class (melee, casters, hybrids),
  three places from left to right; the next one goes when the first is
  already on someone (from another paladin) or not learned yet. The aura to
  put up when none is on.
- Reminders: how long before a buff runs out it is reminded, and when
  (never, in a group, always); weapon stones and flasks, main and off hand;
  whose missing buffs to offer (just me, me and my group, everyone I can
  buff).
- A macro to drag to an action bar that casts the next buff (not stones or
  flasks); with the mouse over a player, the buff that player is missing.
- Thanks: an optional /thank to whoever gives you a buff of 5 minutes or
  more (never, outside your group, everyone): once every 5 minutes per
  person, out of combat only, and not for buffs you already had at login,
  reload or zone change.
- /blessyou; English and Portuguese.

Fetch! (build 6)
- Keyring: while the bag bar is anchored to it, the keyring sits in the
  bar's row like one of its buttons, on the same slot background (its own
  icon hidden meanwhile), with the toggle arrow over it.
- While anchored, the right click is Fetch!'s (it hides or shows the bar)
  and no longer opens the keyring too: the keyring takes left clicks only.
  Unanchored it gets both back. Not changed in combat; the next update
  catches up.

Speak! (builds 41 to 43)
- Pinned window: the tab under it is gone. A cog at its top right, shown
  with the mouse over the window, holds its options: background opacity,
  Text alignment (left, centre, right; new), Lock the window and Close
  (unpins the tab; new). The window is dragged by itself. The eye is larger
  and shows struck through while the window is shown (in red where the
  client has no struck through eye).
- The Board's pin button uses the friends list's pin, grey while the tab
  isn't pinned.
- Messages: long words and links wrap instead of being cut, and each line
  is drawn at the width its height was measured at, so lines no longer
  overlap or leave gaps.
- Typing box: the cursor is in it as soon as the Board opens; its text uses
  Friz Quadrata at the chat's size (12 at least); a shift-clicked quest no
  longer goes in twice.

Hide!, Look!: only the version.

Package
- .pkgmeta: SetGo_BlessYou in move-folders, so it is packaged as its own
  folder; the CurseForge release notes come from CURSEFORGE.md (short, for
  players) instead of this file.
- Tests on GitHub at every push to main (tests.yml), not only at a release.

## 1.3.0

SetGo! (builds 73 to 84)
- Share tracked quests (build 79): in a group, a button next to the quest
  filter shares each tracked quest that can be shared and that someone in
  the group hasn't got, one a second; its tooltip says how many.
- Quest filter (build 76): in a zone with no quests in your log, it keeps
  the quests already tracked and only takes out the completed or high level
  ones; Completed, Not Completed and Untrack High Level are skipped when
  they would leave nothing to track, shown in grey in the tooltip, with no
  chat message. Choosing an option already chosen keeps it (All clears).
- Quest filter with an empty tracker (build 79): Blizzard hides the whole
  tracker, so a button of SetGo!'s own stays where the filter was (the
  filter's shape in white with a light shadow), with the same clicks.
- Highlight Shared Quests (build 80, was Shared Quests in Blue): a soft glow
  in the party's blue behind the titles of the quests someone in the group
  is on too, as wide as the title and fading at both ends; the titles'
  colour can't be changed in this client.
- Live preview (build 82): on the profile in use, the Layout tab shows or
  hides action bars 2 to 8 and Blizzard's frames as they are ticked (the
  bars wait for combat to end). Leaving without saving or Undo puts them
  back, with a reload offered when the bars were touched; Apply reloads.
- New marks (build 83): the quest filter option is marked again for Share
  tracked quests, and a module's new options get Blizzard's blue dot, also
  on the module's icon on the Addons tab, until its options are opened
  (the Chat Board option in Speak!).
- Fixes: the Hidden Buffs Icon no longer reads the buffs in combat, where
  they are secret (73); a quest filter click in combat waits for combat to
  end (77); checking whether an atlas exists no longer fails when the game
  doesn't have it, which kept the quest filter and share buttons hidden (81).
- Cleanup (83): ns.CopyProfile and its string, the FORM_TAB_MODULES,
  FORM_TAB_SETTINGS and HOME_SHORT strings; the test of CopyProfile.
- Cleanup (84): ns.DefaultTab and the Opening tab setting left behind when
  its dropdown went in 1.2.0, with its SETGO_TAB strings; W.Paragraph,
  the round icon's SetRoundShown, the NONE string and unused locals.

Hide! (builds 26 to 27)
- Rules (build 26): each card is a rule (up to 10, "New rule" at the
  bottom) with a Frames dropdown that picks its frames by kind (Check all,
  Uncheck all; a frame is in one rule only), its conditions, Show or Hide,
  its out of combat delay and, with action bars 1 to 8, its cooldown icons.
  The Anchored frames dropdown goes. Existing cards become rules with their
  frames and the frames that followed them; cards with the same settings
  become one rule.
- Cleanup (27): the unused FrameLabel and its string.

Speak! (builds 20 to 40)
- Chat Board (builds 20 to 38, replaces Copy chat): a narrow window in
  SetGo!'s style for everything that isn't players talking to you: public
  channels, system messages, commands' and addons' output, loot, money,
  currency, experience, honor, reputation, skill ups, crafting,
  achievements, battlegrounds, creatures and more; player chat can be
  chosen too. Two side tabs, Channels and Whispers. Channels: tabs as in
  the chat (new, rename, delete, drag to reorder, page arrows when they
  don't fit); the cog picks each tab's channels and kinds of message and
  whether it keeps its history (the last 100 messages of each kind, up to
  an hour old, after a reload or login). Whispers: a tab per conversation
  (whispers and Battle.net), saved or cleared at logout. A typing box with
  its destination per tab; Enter sends, / goes to the chat as a command;
  the chat's Enter goes to the Board while it is open. The pin shows a
  tab's new messages over the game while the Board is closed, fading after
  a set time, with an optional alert sound and task bar flash; the pinned
  window moves, resizes, has an opacity and a lock, and an eye to hide it.
  The cog can hide chosen addons' lines from the main chat. Search, All,
  None and Copy for ticked messages. Opens from the settings button's menu
  or a key (Bindings.xml, new). Opening it no longer fails on the typing
  box's menu (28).
- New mark (39): Blizzard's blue dot on the Chat Board option. Cleanup:
  an unused constant and the OptionalDeps on the old SetGo_Chat.
- Cleanup (40): the unused SetClassIcon.

## 1.2.0

SetGo! (builds 42 to 72)
- New window (build 55): Blizzard's portrait frame with the collections'
  background and white text; a narrow column of profiles drawn as the
  character select's cards, dragged or moved with their arrows to reorder
  them; + New opens a new profile at once; the last backup at the bottom;
  a gear for SetGo!'s settings. Each profile has three tabs: Layout (one
  Edit Mode dropdown with the profile's own layout, New layout, Blizzard's
  layouts, SetGo! presets, your layouts and Copy from; bars and frames as
  checkboxes; character settings and keybinds each Global, Profile or Copy
  from, bar slots Global or Profile), Addons (the modules and the other
  addons in one list, as the game's addon list, options opening in place)
  and Interface Tweaks. The window opens where Blizzard's windows open, or
  beside the one already there (build 66).
- Settings page (build 65, the gear, Settings.lua and Changelog.lua), in
  place of SetGo!'s and the modules' pages: General (minimap icon, addon
  compartment, mute SetGo!'s sounds, window size, keybinds), Chat messages,
  Modules (switch them all off, each module's keys), Errors (the last 20 of
  SetGo! and its modules, ready to copy; works alongside BugGrabber) and
  About (version, GitHub, the tour), with a Changelog tab.
- A character without a profile gets one at once, nothing applied: the
  account's first character a profile of the game as it is, named after it;
  others the favourite (or the first). The welcome window (Welcome.lua) and
  the first profile's guide are gone (build 66).
- New features are marked as Blizzard does: "New" on the Interface Tweaks
  tab and a blue dot on each new option, gone once seen; a one-time tip for
  players who knew the old window (build 66). "New" also beside the gear
  until the settings page opens, and beside Hide!'s "In an instance" in the
  conditions menu until pointed at; the tab's "New" sits where Blizzard
  puts it on its top tabs (build 72).
- Interface Tweaks, Hidden Buffs Icon (build 45): while the buffs' arrow
  hides the long buffs, an icon next to it shows how many there are; mouse
  over it for the list with the time left on each.
- Interface Tweaks, Shared Quests in Blue (build 71): in the objective
  tracker, the titles of the quests someone in your group is on too show in
  the party's blue.
- Quest filter button (build 51): the right click menu combines Current
  Zone or one zone, Untrack High Level and Track Shared Quests (the quests
  your group is on), with Completed or Not Completed over all of them; the
  left click applies the kept filter again. A filter that matches nothing
  leaves the tracker as it was.
- SetGo! Tracker (builds 60 to 67): drawn as the minimap's day and night
  indicator and placed opposite it, at a fixed spot (a spot it was moved
  to before is forgotten).
- Fixes: Open All Bags with Right Click opens every bag (42) and no longer
  blocks using items from them (44, 46); the Tracker switches to another
  skill on the next left click without turning the first one off (46);
  the Better XP bar's dividers move with its width (67), and with Unified
  Bar the bar shown over the first keeps its size and place when Status
  Bar 2 has another size in Edit Mode (70); the Unified Bar no longer
  triggers a blocked action when first set up in combat, and the Tracker's
  icon no longer turns grey in combat (71).
- Cleanup: the old form's pieces (the icon picker, the old tabs' cards and
  helpers), the old window's leftovers, importing over an open profile
  (Import always makes a new profile) and about 50 strings nothing used.
- Tests: the new tabs (Layout, Addons, Interface Tweaks), Import from the
  profiles' menus, no first profile guide; Changelog.lua and Settings.lua
  in the load list; the mock frames have a scale.

Hide! (builds 18 to 25)
- Cards (builds 19 to 24): the page shows a card for each frame you hide
  and a "Hide frame" card that picks another one by kind; the X takes it
  out. Each card has the conditions, Show or Hide, an "Anchored frames"
  dropdown (the frames anchored to it in Edit Mode that follow its rule;
  none by default; it replaces the general anchors switch), its own out of
  combat delay and, on action bars, its own "Show abilities on cooldown".
  Existing rules, anchors, delay and cooldown icons carry over.
- "In an instance" condition: dungeons, raids, battlegrounds, arenas and
  scenarios. "In a party" and "In a raid" are now one condition, "In a
  group" (build 19).
- Cooldown icons no longer show in the middle of the screen for buttons a
  bar doesn't use (build 18).

## 1.1.0

SetGo! (builds 29 to 41)
- UI Tweaks, SetGo! Tracker (build 29, named so in build 31): a round
  button on the minimap, under the day and night button, for the tracking
  skills (herbs, minerals, treasure, beasts and others). In colour while
  one is on, grey while off, and not there without a tracking skill. Left
  click turns it on or off, in combat too, on mouse up (build 37); right
  click opens a menu to choose which one (kept per character) and Unlock
  frame to drag it elsewhere (build 41, kept for the account). Default
  place and size set in build 40. Fixes: the clicks work whichever way
  "cast on key down" is set (31); minimap button collectors such as
  Leatrix Plus's no longer take and hide it (32).
- UI Tweaks, Open All Bags with Right Click (build 31): a right click on
  the backpack button opens or closes all the bags; a left click still
  opens only the backpack. Build 36: decides from the bags as they were
  before the click (any open: close all; none: open all).
- UI Tweaks, Quest filter button (build 38): next to the objective
  tracker's minimize button. Left click tracks only the quests of the
  current zone; right click opens a menu with All, each zone of the quest
  log and Untrack High Level (build 39: stops tracking quests 3 or more
  levels above yours). Each click filters once; the last filter shows in
  its tooltip (kept per character).
- UI Tweaks, Simplified Minimized Tracker (build 39): while the objective
  tracker is minimized, only its minimize button shows.
- UI Tweaks, action bar art (build 31): the bars are chosen in one
  dropdown with a box per bar, instead of a checkbox each.

Hide! (build 17)
- The time on the cooldown icons uses the font and size of Blizzard's
  buttons, instead of a much larger one.

Speak! (build 5)
- Copy chat keeps the chat's own colours, with a blank line between
  messages.

## 1.0.0

SetGo! (builds 18 to 28)
- Addons switched on or off in the game's addon list are saved to the
  profile in use when the list closes with Okay, if the profile has Change
  addons ticked (Addons.lua). Changing them there wasn't kept by the
  profile, and applying it later switched them back.
- Key bindings: SetGo!, Fetch! and Look! share one "SetGo!" section of
  Blizzard's Key Bindings (Bindings.xml of each), instead of being split
  between AddOns and Other.
- UI Tweaks (Tweaks.lua), a page in the SetGo! tab: experimental changes to
  Blizzard's interface. Each profile keeps its own set, saved at once and
  switched with the profile, but they aren't part of it (not copied,
  exported or in presets); a new profile starts with all of them off.
  - Quest item sparkles: quest items on the ground always show the game's
    loot sparkle, even after a graphics preset turns it off.
  - Action bar art: action bar 1's art (the frame, the slot behind each
    button and the dividers) on any of action bars 2 to 8, each with its
    own switch.
  - Better XP bar (build 23): the experience and reputation bars can be
    made narrower than Blizzard allows, from 25% to 100% of their width in
    1% steps. Unified Bar: while you track a reputation, one bar instead of
    two; a right click switches between experience and reputation (it
    starts on experience at every login). Builds 24 to 28: the frame art
    keeps Blizzard's anchor, the bars keep the place this client gives them
    and line up with the art, the bar each container shows is told in a
    way that works on this client, either of Blizzard's two bars can hold
    experience or reputation (this client puts reputation in the main
    one), the right click is caught over the bar even where the bars don't
    take the mouse, and the second bar's dividers no longer show while it
    is hidden.
- Art.lua: the action bar art pieces, shared by the UI Tweaks and Fetch!.
- Module rows marked profileOnly show only on the profile form, not on the
  module's page (Data.lua).
- Cleanup: the Switch! module is not part of the package (it was dropped
  before release), with its entry in the module list, its strings and
  Hide!'s check for it.
- Tests: Art.lua and Tweaks.lua in the load list.

Fetch! (builds 3 to 5)
- The "Fetch!" heading no longer shows up as a stray entry in the Key
  Bindings list; its buttons are in the "SetGo!" section.
- The bar art uses SetGo!'s Art.lua; it looks the same.

Hide! (builds 8 to 16)
- Buffs and Debuffs: the player's buffs and debuffs can be shown or hidden
  with conditions, each with its own rule.
- Cooldown icons over hidden bars have the action buttons' frame and
  rounded corners, with the swipe inside the frame. Builds 11 to 15: the
  art sits as on Blizzard's buttons, with the icon a little larger to fill
  the frame, so it is no longer cut and lines up, also on bars hidden since
  login. Build 16: the art's sizes and positions are gathered in one place
  in Cooldowns.lua.

Speak! (builds 3 and 4)
- Copy chat, in the settings button's menu: opens the selected chat
  window's text in a large window in the middle of the screen, as plain
  text and already selected, ready for Ctrl+C.

Look! (build 5)
- Its keybind is in the "SetGo!" section of Key Bindings.

## 0.11.2

SetGo! (builds 16 and 17)
- Settings are read again each time Blizzard's Options window opens (and
  also after a reload, not only at login), so a change made there is never
  missed (Profiles.lua, Data.lua: ns.ResetSettingLists, Init.lua).
- A message in chat when settings change on a character with no profile in
  use, instead of nothing (MSG_SETTINGS_NO_PROFILE).
- Action bars 2 to 8 and the other elements a profile switches on
  (Personal Resource Display, Cooldown Manager, External Defensives, Damage
  Meter, Swing Timer) are saved to the profile in use (p.ui, never the
  shared set) when Blizzard's Options window closes. Switching them there
  wasn't kept by the profile, and applying it later switched them back.
- Cleanup: unused strings (TAB_GAME, FORM_TAB_OPTIONS, NP_COPY_OPTIONS_DESC)
  and the old "options" alias of the form's Settings tab.

## 0.11.1

SetGo! (build 15)
- Profiles keep the keybinds other addons set from their own menus
  (Bartender, Dominos and the like), not only the ones set in Blizzard's
  Key Bindings menu (Keybinds.lua). A Blizzard keybind changed by another
  addon is still not saved.

Hide! (build 7)
- While Blizzard's Quick Keybind mode is open, every frame Hide! hides is
  shown, as in Edit Mode, so hidden action bars can be given keys.

Look! (build 4)
- While Blizzard's Quick Keybind mode is open, the camera lets go of the
  mouse, so the buttons can be clicked to give them keys.

## 0.11.0

SetGo! (build 14)
- Backup page (Backup.lua), second page of the SetGo! tab: a backup holds
  the profiles (with their order and the Global set), SetGo!'s and the
  Quick Menu's options, Blizzard's account settings, the account's Edit
  Mode layouts and the macros (account and this character's). The game
  keeps the last five (SetGoDB.backups). Each can be applied part by part
  (after asking; the interface reloads), exported as a code (SGB1:, with
  Blizzard's CBOR, Deflate and Base64) to keep in a file, or deleted; a
  code can be imported. What sits on the action bars and other addons'
  data aren't in it.
- Tests: backups kept, read back from their code, deleted.

## 0.10.2

SetGo! (build 12)
- A module's tips (Fetch!) count as seen once they start, so they no
  longer show again on every login when the last one, which waits for a
  flyout to open, was never reached. Nothing shows while the help tips
  can't show (combat).

## 0.10.1

SetGo! (builds 9 to 11)
- Presets retuned (Retail UI's layout and module options), with
  descriptions by width: two bars, one and a half, one.
- The first profile's guide (Wizard.lua) is gone: Blizzard's help tips
  walk through the profile form itself (Tour.lua, ns.StartGuide), and Show
  the tour replays them.
- Current configuration preset: a profile of the interface as it is now,
  named My Profile 1 with the class icon.
- Presets menu: pick one, then Apply (at once) or Customize (the form,
  filled in from it).
- Profile form: tabs Layout, Settings, Modules, Addons; Back and Next at
  the bottom, Save and Apply always in the middle.
- Info buttons next to the harder options, with a longer explanation; their
  tooltips are one short line.
- After the first profile, a tip on the minimap button: Quick Menu,
  favourites, Shift+click.
- Help tips inside the SetGo! window are no longer covered by its buttons.
- The guide's strings and ns.FormModuleItems, used by nothing, gone.

Fetch! (build 2)
- Three tips the first time it is on: dragging onto a button, opening a
  flyout, keys 1 to 6 in a flyout.

Hide! (build 6), Speak! (build 2)
- No tip in the tour any more.

## 0.10.0

SetGo! (builds 4 to 8)
- Window size: a checkbox and slider (75% to 150%) on the SetGo! page;
  the SetGo! window, the guide and the Quick Menu follow it
  (ns.ScaleFrame), applied with the page's Apply button.
- GitHub button on the SetGo! page: a popup with the address to copy.
- SetGo! page grouped under General, Window size, Keybinds and Help; the
  tour and GitHub buttons side by side at the bottom.
- Options with a checkbox and a slider show both on one line.
- Import is a menu, as Export: Character settings and Keybindings (off
  each time), then Import.
- Import: when the layout in the code doesn't load in this game,
  everything else is still imported and the Layout tab asks for one.
- Tour: a tip next to a frame at the edge of the screen moves to the side
  with room, so its button stays on screen.
- ns.AceOfAddon, called by nothing, gone again (it came back with a build
  made from an older copy).

## 0.9.3

New version numbering: one public version for the whole package (SetGo!
and its modules), 0.x while in beta. 0.9.3 follows 0.34.3. Each addon's
own build is in its toc as X-Build.

SetGo! (build 3)
- Addons tab cards: the Ace3 profile field sits on the first line, next to
  the checkbox; the "+ N addons" button sits centred under a thin rule.
- Change addons switches the other addons on and off for this character
  (by its GUID, as the game's addon list does), so applying the profile no
  longer keeps asking to apply again.
- ns.AceOfAddon, called by nothing, gone.

Hide! (build 5)
- Names out of combat and the hidden buffs icon, tried in test builds and
  taken out: the names they hid go back to the player's values, and their
  saved data goes.

## 0.30.0 to 0.34.3

- Addons tab in a profile (Addons.lua), shown while there are other addons:
  - Change addons: the profile switches the other addons on or off on this
    character, as the game's addon list does (a reload). Addons installed
    later are left as they are; SetGo! and its modules stay on the Modules
    tab. Each addon shows its icon, version (red when out of date), author
    and the addons that go with it.
  - Ace3 addons: the profile each one switches to when the profile is
    applied, or Don't change. Only the name: a profile the addon doesn't
    have here is skipped. Addons switched on by the profile get theirs
    after the reload.
- Export: character settings and keybinds can go too, ticked in the
  Export menu (off each time). Import puts them in the profile's own set;
  settings this game doesn't have are left out, and said so.
- The code is compressed with Blizzard's own functions (SGP2:); older
  codes (SGP1) are still read.
- Apply counts the addons and Ace3 profiles to change.

## 0.29.1, Fetch! 0.12.2, Hide! 0.7.2

Cleanup only: nothing changes in the game.

- Code nothing calls any more, gone: the old Quick settings page, account
  layouts made by SetGo!, and functions and aliases left from earlier
  versions.
- Strings nothing shows, gone (EN and PT), and older copies of strings a
  later version replaced.
- The author's tools are no longer in the addon: /setgo template, /setgo
  find, /setgo report, /fetch dump and /fetch debug.

## 0.29.0

- A new profile starts on a presets menu: Blizzard's two layouts, side by
  side, then SetGo!'s presets. Picking one applies it at once, after asking
  (the interface reloads). Custom opens the profile's tabs; Back on the
  first tab returns to the menu. The guide's Presets step uses the same
  menu.
- A Blizzard layout as a preset: its layout only, the modules off, and
  settings, keybinds and bar slots on Global.
- The presets are gone from SetGo!'s page and from Copy from.
- Layout tab: no "This profile" cell. A profile keeps its own layout, with
  nothing picked, until another is picked.
- Edit Mode opens after the reload only for a layout made with + New, never
  for a preset or an import.
- The guide's texts no longer say Edit Mode opens after saving: they say
  to open it once the profile is applied.
- Quick Menu: Show silhouette when obscured (when the client has it); Quiet!
  with its short name.

## 0.28.0, Fetch! 0.12.1

- The Fetch! bar (place, size, buttons, art) goes with the profile's
  layout: saved in the profile when Edit Mode closes, put on when the
  profile is applied, and carried by Copy from, export, import and the
  presets (a new F part in the code; older versions read past it).
- Modules can keep data per layout with GetLayoutData(name) and
  SetLayoutData(name, data) in SetGo.RegisterModule.
- Profiles from before take their bar from their layout the first time it
  is written.
- The three presets exported again, with their bar (Battle for Azeroth UI,
  "for" in lower case).

## 0.27.1

- The SetGo! layout is made the one in use (as Edit Mode does: announced,
  then switched to), not Blizzard's.
- Edit Mode opens after the reload only for a layout made with + New. The
  guide and the presets don't open it.

## 0.27.0

- A profile keeps its Edit Mode layout inside it, as text. Each character
  has one SetGo! character layout, "SetGo!: <profile>", rewritten when the
  profile changes: the account's layout slots are no longer used.
- What you change in Edit Mode goes back into the profile in use when Edit
  Mode closes. On another character with that profile, SetGo! asks before
  putting the newer layout on.
- Profiles from before read their layout's text the first time it is
  needed. The account layouts SetGo! made before stay where they are.
- Profile form, Layout tab: "This profile" keeps its layout; picking
  another starts it again from that one.
- /setgo tour.
- Preset Battle For Azeroth UI updated.

## Fetch! 0.11.0 to 0.12.0

- From the Fetch! conversation: bar art (Art.lua), snapping (Snap.lua) and
  /fetch dump (Dump.lua).

## Fetch! 0.10.1, Hide! 0.7.1, Speak! 1.0.3

- Their tips in SetGo!'s tour: Fetch! at its bar, Speak! at the chat,
  Hide! in the middle of the screen.

## 0.26.0

- The tour: Blizzard's help tips, one at a time, over the minimap button
  (the Quick Menu) and the modules that are on. It starts once after the
  first profile (when Edit Mode closes after the reload), and from
  SetGo!'s page (Show the tour). Modules add their tips with a "tour"
  field in SetGo.RegisterModule.

## 0.25.1

- The presets: Forever UI, Battle For Azeroth UI and Retail UI (in place
  of the test one).

## 0.25.0

- Quick! is part of SetGo!: the Quick Menu, on the minimap button's click
  (Shift+click: SetGo!). Its key is on SetGo!'s page. The SetGo_Quick
  folder is switched off if it is still there, and can be deleted.
- The guide: a welcome page with what a profile keeps; a Presets page
  (Custom goes on; skipped while there are none); name, icon and the screen
  on one page; then the modules. Leaving reloads only when action bars
  were switched.
- Presets (PresetData.lua): on SetGo!'s page (each makes a profile of its
  own and applies it) and in Copy from on a new profile. A test one:
  Minimal.
- Export and import carry the layout, what it shows and the modules only:
  character settings, keybinds and bar slots stay with the player.
- "Bar Slots" for what sits on the action bars.

## 0.24.1

- The guide's screen step switches the action bars and Blizzard's
  elements through Blizzard's own settings, so they show at once. Leaving
  after such a change puts the screen back and reloads (from Blizzard's
  popup), to clear what the preview touched.
- Import on a profile already made replaces it (asked first; its name
  stays, nothing is kept until saved). On a new profile, as before.
- New profile form: Back, next to Next.
- Copy from on the header: a field a little darker, with Blizzard's arrow.
- The reload note sits under the module list.

## 0.24.0

- The first profile has its own guide, a book of one page in four steps:
  what a profile is (or Skip, straight to SetGo!), name and icon (and the
  presets that come with SetGo!, applied at once), the screen (action bars
  and Blizzard's elements switch on at once, and go back if you leave
  without saving) and the modules, each with what it does. Settings,
  keybinds and action bars start on Global. Shown while the account has no
  profile; new profiles after that use the form.
- Presets: PresetData.lua lists exported profiles (none yet); the guide
  shows them when there are any.
- Profile form: Import profile on the header, next to Copy from.
- Module switches carry an asterisk; changing one shows "These changes
  require a reload."

## 0.23.1

- Quick! first in the module list, and on until switched off.

## 0.23.0

- Module pages (and SetGo!'s) open with a header: round icon, name and
  what it does.
- Settings tab: Copy from is Blizzard's dropdown, on Global too (it asks
  first: the shared set changes for every profile on Global). Global
  action bars have none.
- Action bars copied into the profile in use wait for Apply; moving a
  button meanwhile doesn't overwrite them.
- Closing with unsaved changes: Apply and Exit saves and applies.
- Minimap button: click opens Quick! when it is on (Shift+click: SetGo!);
  the menu's Configure opens SetGo!.
- Quick! 1.1.0: Open SetGo! on top, Always Show Nameplates, Quiet! as a
  checkbox.
- Look!: new icon.

## Speak! 1.0.2

- New defaults: Bordered style, Blizzard's font, background with the mouse
  away at 50%, selected tab 50%, other tabs 25%, tab text size 12, settings
  button 50%. Settings already saved keep their values.

## Hide! 0.6.1

- Cooldown icons show the whole icon, borders included.
- "Show abilities on cooldown" is now first in the Action bars section.

## Hide! 0.6.0

- New in Action bars: "Show abilities on cooldown". While Hide! hides an
  action bar, its abilities on cooldown still show where their button is,
  with the cooldown swipe and the charges left. The global cooldown doesn't
  count.
- The action bar art copy is gone.

## 0.22.0

- Profiles have a Settings tab in place of Options: character settings,
  keybinds and action bars, each Global (shared) or the profile's own, with
  Copy from.
- Changes made in Blizzard's Options window are saved into the profile in
  use (or the shared set), like keybinds and action bars.
- The Game Settings tab, the search and the Blizzard defaults page are gone.
- Module buttons show each module's icon. SetGo! uses a game icon; the
  logo files are gone.

## 0.21.0

First version on GitHub.

- Profiles with three tabs: Layout, Modules and Options.
- Modules: Fetch!, Look!, Speak!, Hide! and Quick!.
- Profiles exported and imported as text, with their settings and modules.
- Closing with unsaved changes asks first; combat closes the window and
  brings it back where it was.
