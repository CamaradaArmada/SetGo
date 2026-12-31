local _, ns = ...

--------------------------------------------------------------------------------
-- The changelog SetGo!'s settings show (its Changelog tab), newest first.
-- Written by the optimization conversation at each public version, from the
-- CurseForge changelog. Plain text: "|cffffd100...|r" for a heading.
--------------------------------------------------------------------------------

ns.CHANGELOG = {
	{
		version = "1.8.0",
		title = "SetGo! 1.8.0",
		text = [[
|cffffd100New features|r
• Switch!: a new module for loadouts. One click changes your talent spec, your equipment set and your SetGo! profile, or only the ones you choose. Pick the loadout in the Quick Menu; make them on the Switch! page.
• Switch! and new equipment: when you put on another piece, it asks if you want to save it to the loadout in use. You can switch that off.]],
	},
	{
		version = "1.7.0",
		title = "SetGo! 1.7.0",
		text = [[
|cffffd100New features|r
• SetGo! in Edit Mode: a round SetGo! button on the Edit Mode window opens every module and the UI Tweaks, to change them while you see the result. The same window opens from the minimap button's menu.
• Options per layout: the options of Fetch!, Hide!, Speak! and BlessYou!, and the UI Tweaks, are kept for each Edit Mode layout. Changing layout puts its own on. Yours carry over to every layout.
• SetGo! XP Bar and SetGo! Menu: SetGo!'s own experience bar and game menu, instead of Blizzard's. Move them and set their size and style in Edit Mode.
• SetGo! Toasts: a new UI Tweak. Loot, achievement and other pop-ups, and the loot rolls, where you want them; the pop-ups can wait for the end of combat.
• Damage meter: new UI Tweaks to fade its title bar, stretch it with the mouse, and choose the bars' direction and order.
• Speak! Expanded chat (replaces the Chat Board): a bigger window over the chat, with its tabs, your own tabs, whispers and friends online. Pin tabs to keep them on screen.
• Fetch! Combat wheel: a button's key opens the wheel at once, in combat too. Point at a slot and let go to use it.
• BlessYou!: reminders for tracking skills and weapon oils, and for Righteous Fury when your role is tank.

|cffffd100Improvements|r
• Quick Menu: it opens in combat too, and changes your profile and equipment set. A plus shows or hides the other addons' buttons.
• SetGo!'s settings and the backups are in the game's Options, under AddOns.
• Profiles: keybinds and bar slots are always the profile's own, each profile can switch modules off, and you can have up to six favorites.
• BlessYou!: its windows are moved in Edit Mode, all your class's buffs share one reminder, and a party member's buff is changed from the menu on their unit frame.
• Fetch!: flyouts open away from the nearer edge of the screen.

|cffffd100Removed|r
• The Look! module and the Quick Menu's Quiet!. You can delete the SetGo_Look folder if it is still there.

|cffffd100Fixes|r
• A profile's keybinds are no longer lost when applying it reloads the interface.
• The glow on shared quests no longer blinks.
• BlessYou!'s macro no longer clears what you are typing in the macro window.]],
	},
	{
		version = "1.6.0",
		title = "SetGo! 1.6.0",
		text = [[
|cffffd100New features|r
• Micro Menu: a new UI Tweak for the small bar with the Character, Professions and other buttons. Simplified hides the bar's frame and background; Minimal Monochrome and Minimal Colored show a simple icon on each button. Spacing and Fade Icons too. Kept for the Edit Mode layout in use.
• BlessYou! minimized reminders: a reminder dismissed with the right click goes onto a small round button with how many there are. A click brings back the first one; Ctrl + drag moves it.
• BlessYou! refresh: with nothing missing, the button and the macro refresh a buff on the player under the mouse, your target or you, and say why when they can't.

|cffffd100Improvements|r
• SetGo! window: UI Tweaks and Settings are buttons with their names, and a Back button takes you to where you were.

|cffffd100Fixes|r
• Applying a profile no longer freezes the game while it puts its keybinds on.
• Fetch! Wheel: letting go of the key after using a slot no longer uses the slot under the mouse too.
• Look!: the shoulder camera works with the game's motion sickness settings on.]],
	},
	{
		version = "1.5.0",
		title = "SetGo! 1.5.0",
		text = [[
|cffffd100New features|r
• Minimap buttons: a new Interface Tweak. It gathers the other addons' minimap buttons in the Quick Menu: all of them, or only the ones you pick. Buttons from addons you add later are gathered too.
• Fetch! Wheel: a new Flyout style in Edit Mode. The flyout opens as a wheel around the mouse, with the button's own action in the middle. Hold the button's key, point at a slot with the mouse and let go to use it.
• Fetch! with your profiles: what's on the Fetch! buttons and flyouts is kept with each profile's action bars and put back when you switch profile or talents.
• Speak! Chat text size: one size for the messages in every chat window.
• Quest filter: a new Both choice shows completed and unfinished quests and keeps the zone.

|cffffd100Improvements|r
• Interface Tweaks are the same for every profile and character on the account, on a wrench button next to the gear. The bars' art and the XP bar's width follow the Edit Mode layout in use. Your current profile's tweaks carry over.
• Profile window: modules and other addons have separate tabs, Modules and Addons.
• Quick Menu: SetGo! and Blizzard's windows are a row of icons at the top.
• Explanations show as an "i" at the end of their row, read with the mouse over it.
• BlessYou! macro: it picks the buff when you press it, the player under the mouse first, and casts every buff of yours whatever the button's reminders say.

|cffffd100Fixes|r
• Fetch!: mounts work on the buttons, and picking up or dropping a potion no longer drinks it.]],
	},
	{
		version = "1.4.0",
		title = "SetGo! 1.4.0",
		text = [[
|cffffd100New features|r
• BlessYou!: a new module with one button for your buffs: what you're missing, what your group is missing, and a buff back for whoever buffs you. Left click casts it. It uses group versions and greater blessings when they're worth it; paladins set a blessing priority by kind of class. A party menu changes each player's buff for as long as you're in that party, a macro casts the next buff from your bars, and it can /thank whoever buffs you. Type /blessyou, or open its settings in SetGo!.
• Damage Meter Reset Button: a new Interface Tweak. A button next to the damage meter's session menu clears every session, current and overall, in one click.
• Quick Menu: buttons for Blizzard's Cooldown Manager settings, Click Casting and Quick Keybind Mode.

|cffffd100Improvements|r
• Share tracked quests: one quest at a time, waiting for everyone's answer, so the server no longer turns them down. The tooltip shows each member's answer, a busy player gets the quest again at the end, and a click stops sharing.
• Minimap button menu: shortcuts to the windows of your modules, such as BlessYou!'s buff menu.
• Speak! pinned window: its options are on a cog at the top right, with a new text alignment and a Close button; the eye shows struck through while the window is shown.
• Speak! Chat Board: long links and words wrap instead of being cut off, and the cursor is in the typing box as soon as the Board opens.
• Fetch! keyring: it sits in the bag bar like one of its buttons, and its right click only hides or shows the bar.

|cffffd100Fixes|r
• 3 performance improvements or bug fixes.]],
	},
	{
		version = "1.3.0",
		title = "SetGo! 1.3.0",
		text = [[
|cffffd100New features|r
• Speak! Chat Board (replaces Copy chat): a window for everything that isn't players talking to you, so the chat can stay for talking: public channels, system messages, what commands and addons print, loot, money, experience, reputation, achievements and more. Tabs work as in the chat, each with its own channels and kinds of message, and can keep their history after a reload. A Whispers side has a tab per conversation. It has a typing box, a search, and Copy for the messages you tick. Pin a tab to see its new messages over the game while the Board is closed, with an alert sound if you want one. Opens from the chat settings button's menu or a key in Key Bindings.
• Share tracked quests: in a group, a button next to the quest filter shares each tracked quest that someone in the group hasn't got.

|cffffd100Improvements|r
• Quest filter: in a zone with no quests in your log, it keeps the quests you already track, and a filter that would leave nothing to track is skipped, shown in grey in the tooltip instead of a chat message. Arriving in a new zone no longer empties the tracker.
• Quest filter with an empty tracker: the filter button stays where it was, so you can always bring quests back.
• Highlight Shared Quests (was Shared Quests in Blue): a soft blue glow behind the titles of the quests your group is on too, since this client can't recolour the titles.
• Live preview: on the profile in use, action bars and Blizzard's frames show or hide on the Layout tab as you tick them, so you see them before applying.
• Hide! Rules: each card is now a rule with its own frames (picked by kind), conditions, Show or Hide, delay and cooldown icons, so frames that show and hide together are set up once. Your cards carry over.

|cffffd100Fixes|r
• 5 performance improvements or bug fixes.]],
	},
	{
		version = "1.2.0",
		title = "SetGo! 1.2.0",
		text = [[
|cffffd100New features|r
• New SetGo! window: Blizzard's portrait frame with a narrow column of profile cards (drag or use the arrows to reorder them), + New to start a profile at once, and three tabs per profile: Layout, Addons and Interface Tweaks. It opens where Blizzard's windows open.
• Settings page: the gear opens SetGo!'s settings: minimap icon, addon compartment, sounds, window size and keybinds; which chat messages show; switching all modules off; the last 20 errors, ready to copy for a report; and About, with this Changelog.
• Hidden Buffs Icon: a new Interface Tweak. While the buffs' arrow hides the long buffs, an icon next to it shows how many there are; mouse over it for the list with the time left on each.
• Shared Quests in Blue: a new Interface Tweak. In the objective tracker, the titles of the quests someone in your group is on too show in the party's blue.
• Hide! In an instance: a new condition for dungeons, raids, battlegrounds, arenas and scenarios.
• What's new: new features show Blizzard's "New" or blue dot until you've seen them.

|cffffd100Improvements|r
• A profile from the start: every character gets a profile at once, with nothing changed in the game, so there is always somewhere to keep your settings. The welcome window and first profile guide are gone.
• Quest filter button: combine a zone, Untrack High Level and the new Track Shared Quests, then Completed or Not Completed over all of them; a left click applies the kept filter again after changing zone.
• Hide! cards: the page shows a card only for each frame you hide, each with its own conditions, out of combat delay, cooldown icons and an Anchored frames dropdown to choose which frames follow it.
• Hide! In a group: In a party and In a raid are now one condition, so the list stays short.
• SetGo! Tracker: now drawn like the minimap's day and night indicator and placed opposite it, so it looks like part of Blizzard's minimap.

|cffffd100Fixes|r
• 10 performance improvements or bug fixes.]],
	},
	{
		version = "1.1.0",
		title = "SetGo! 1.1.0",
		text = [[
|cffffd100New features|r
• SetGo! Tracker: a new UI Tweak. A round minimap button for your tracking skills (herbs, minerals, treasure and others), in colour while on and grey while off. Left click turns it on or off, even in combat; right click picks which one.
• Open All Bags with Right Click: a new UI Tweak. A right click on the backpack button opens or closes all your bags at once; a left click still opens only the backpack.
• Quest filter button: a new UI Tweak, next to the objective tracker's minimize button. Left click tracks only the quests of your current zone; right click offers All, each zone in your quest log, and Untrack High Level.
• Simplified Minimized Tracker: a new UI Tweak. While the objective tracker is minimized, only its minimize button shows.

|cffffd100Improvements|r
• Action bar art: the bars are now chosen in one dropdown, instead of a checkbox each, so the UI Tweaks page stays short.
• Speak! Copy chat: the copied text keeps the chat's own colours, with a blank line between messages, so it reads like the chat.

|cffffd100Fixes|r
• 4 performance improvements or bug fixes.]],
	},
	{
		version = "1.0.0",
		title = "SetGo! 1.0.0",
		text = [[
|cffffd100New features|r
• UI Tweaks: experimental changes to Blizzard's interface. Each profile keeps its own set, switched with the profile; a new profile starts with all of them off.
   - Quest item sparkles: quest items on the ground always show the game's loot sparkle, even after a graphics preset turns it off.
   - Action bar art: action bar 1's art (the frame, the slot behind each button and the dividers) on any of action bars 2 to 8.
   - Better XP bar: the experience and reputation bars can be made narrower than Blizzard allows, from 25% to 100% of their width. With Unified Bar, a tracked reputation shares one bar with experience, and a right click switches between them.
• Hide! Buffs and Debuffs: your buffs and debuffs can now be shown or hidden with macro conditions, each with its own rule.
• Speak! Copy chat: in the settings button's menu, opens the selected chat window's text in a large window, ready for Ctrl+C.

|cffffd100Improvements|r
• Profiles keep your addon list: addons switched on or off in the game's addon list are saved to the profile in use when you close it with Okay (if the profile has Change addons ticked).
• All keybinds in one place: SetGo!, Fetch! and Look! keybinds sit together in their own "SetGo!" section of Blizzard's Key Bindings.
• Hide! Cooldown icons: the icons over hidden bars now have the action buttons' frame and rounded corners.

|cffffd100Fixes|r
• 10 performance improvements or bug fixes.]],
	},
}

--------------------------------------------------------------------------------
-- What is new in this version: a blue dot on each one (its key, as the
-- page's item says it with newKey), and Blizzard's "New" on the tab that
-- holds them while any dot is still unseen. Reviewed with César at each
-- public version: a feature stays new in the version it comes out and the
-- next one.
--------------------------------------------------------------------------------

-- key = where its mark is: "tweaks" ("New" beside the Interface Tweaks
-- button, the wrench, until its page opens), "gear" ("New" beside the gear until the settings page
-- opens), "hide" ("New" beside the condition in Hide!'s menu until it is
-- pointed at), "module" (a dot on a module's option, its newKey, and on the
-- module's icon on the Addons tab, until its options are opened)
ns.NEW_FEATURES = {
}

-- new and not seen yet by this account
function ns.IsNew(key)
	if not (key and ns.NEW_FEATURES and ns.NEW_FEATURES[key]) then
		return false
	end
	local seen = ns.db and ns.db.newSeen
	return not (seen and seen[key])
end

function ns.SeeNew(key)
	if ns.db and key then
		ns.db.newSeen = ns.db.newSeen or {}
		ns.db.newSeen[key] = true
	end
end
