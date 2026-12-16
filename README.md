<p align="center"><img src="media/logo.png" width="128" alt="PassLoot Forever logo"></p>

# PassLoot Forever

English | [Français](README.fr.md)

A complete rewrite of **PassLoot** (by nebula169) for **World of Warcraft: Forever** (interface 16001).
Same core purpose: automatically roll **Need / Disenchant / Greed / Pass** on group loot, using your own rules.

**Author of this version: Doel** - based on PassLoot, by nebula169.

![](screenshots/rules-en.jpg)

## Installation

Copy the `PassLootForever` folder into the AddOns folder of your WoW Forever client.
The folder name must match the `.toc` file name. Restart the client if the addon does not show up.

## Getting started

1. Type `/plf diag`: it checks that the loot-roll functions exist on your client.
2. `/plf` opens the window. It is also available through **Options > AddOns tab > PassLoot Forever** and the minimap button.
3. **Rules** tab: five example rules are provided, **disabled**. Tick the ones you want.
4. **Test** tab (or `/plf test <link|ID>`): shows which rule would match, and why, without rolling anything.
5. Optional: **roll bars** (Options tab, off by default), in place of the game's roll window: one bar per item rolled in your group, with the four choices, the number of players behind each and the winner.

See `USER_GUIDE.md` for a step-by-step guide.

## How rules work (same as PassLoot)

- Rules are checked from top to bottom; **the first one that matches decides**.
- Inside a rule: several conditions of the **same type** = **OR**; **different** types = **AND**; "Exclude" = "and NOT".
- The chosen action is the first choice the game **actually offers**, in the order Need > Disenchant > Greed > Pass.
  If the rule matches but no choice is possible, the item is ignored (you decide).
- A rule without an action never rolls. A rule without conditions applies to every item (a warning is shown).

## Available conditions

Quality, item type (class/subclass), equipment slot, usable by my class (now / later / never),
item level, **item level gain vs equipped**, **stat score gain vs equipped** (stat weights per class and spec), **recipe status** (not learned yet and my profession / already learned / not my profession),
required level, binding, name (contains / exact / starts with / pattern), **item ID** (the item name shows next to the ID), vendor price (in gold), amount owned,
roll option available, instance type, group type, zone name.

## Commands

`/plf` window · `/plf on|off` · `/plf test <link|ID|name>` · `/plf profile <name>` · `/plf diag` · `/plf minimap` (show/hide the minimap button) · `/plf bars` (show/hide the roll bars) · `/plf bars move` · `/plf rolls` (last group rolls) · `/plf tip <item>` · `/plf debug`  (alias: `/passloot`)

## Languages

English by default. The whole interface and the chat messages are translated into French on French (`frFR`) clients.
Other clients use English.

## Changelog

- **5.3.1**: a scrollbar in the drop-down lists that scroll (conditions, item types...).
- **5.3.0**: **export / import of rules** (Rules tab): an Export button gives the text of one rule; Import adds the rules of a rule or profile text to the current profile, disabled. **Usable by my class**: rogues can use one-handed axes (WoW Forever), druids cannot use polearms. How to have different rules in battlegrounds (Instance type condition) in the guide; no more "Scenario" in Instance type.
- **5.2.2**: **camera / mouse fix** for the roll bars: an invisible area that grew above the action bars with every loot roll and caught the mouse is gone (the game's roll window is no longer hidden, only made invisible and click-through); the bars only take the mouse on the item icon and the four choices; closing the window also closes an open list.
- **5.2.1**: new **Item ID** condition (type the ID, Shift + click or drop an item; the name shows next to the ID); the Test tab shows the item type and ID; notes in the item type list for "Trade Goods - Parts" (engineering parts) and "Trade Goods - Elemental".
- **5.2.0**: optional **roll bars** (off by default), in place of the game's roll window: one bar per item rolled in your group, with the time left, the four choices and the number of players behind each (names and rolls on hover), click to roll, and the winner with their roll; settings for automatic rolls, how long the result stays on screen (0 to 30 s) and position; commands `/plf bars` and `/plf rolls`; on WoW Forever, automatic rolls are now confirmed by the game's own chat line.

- **5.1.3**: class books (book, codex, tome) for another class no longer count as "Not learned yet, my profession", so a rule can no longer roll Need on them; the "Classes:" line is read more reliably on French clients.
- **5.1.2**: choice of the chat window for messages; automatic rolls checked (confirmation, retry, warning); reliable detection of known recipes on WoW Forever; cloaks counted in Armor - Miscellaneous; recipe line in the Test tab; `/plf tip` command.
- **5.1.1**: first stable release, after a week of beta testing (same features as 5.1.0).
- **5.1.0**: new condition **Stat score gain vs equipped**: compares an item with your gear stat by stat, with weights per class and spec (Score button in the Test tab, which also shows the score and its detail); `/plf diag` checks GetItemStats; layout fixes for larger fonts and some resolutions (option rows, cut labels shown in a tooltip, 1-pixel borders that could disappear).
- **5.0.7**: Options tab: removed the profile help sentence.
- **5.0.6**: profile **export / import** (Options tab): a text to copy and share, imported as a new profile; taller window (less cramped Options tab, one more row in lists); close buttons drawn exactly centred.
- **5.0.5**: Test tab: Shift + click an item puts its link in the box and runs the test right away (works with the newer chat link system); items can also be dragged onto the box; link to the original PassLoot added to the user guides.
- **5.0.4**: minimap button (can be hidden in Options or with `/plf minimap`); Options tab layout fixed (no more overlapping or cut-off text); credits simplified (PassLoot by nebula169).
- **5.0.3**: **Recipe status** filter (two example rules: need on recipes of my professions that I have not learned, pass on recipes I know or that belong to another profession); "Usable by my class" also detects items reserved for another class (red "Classes:" line).
- **5.0.2**: credits (author Doel, link to the original addon); conditions of the same type are OR only (the or/and button from 5.0.1 was removed).
- **5.0.1**: obsolete "(OBSOLETE)" item types are no longer offered.
- **5.0.0**: first version.

## Good to know

- Tested on the WoW Forever client by the author. The engine and the interface were also run against a simulated WoW API (191 checks), and the roll bars against a real evening of group rolls (51 rolls, same winners as the game). `/plf diag` lists the game functions available on your client.
- Forever loot rules (Need eligibility, timers) are not publicly documented; the addon simply reads what the game offers for each roll.
- Recipe status reads the item text ("Already known") and compares it with your professions (class books: with your class); it does not take the required profession skill level into account.
- Secret values: any secret value is treated as missing (never compared, never displayed).
- Old PassLoot rules (`PassLootDB`) are **not** imported.
- Not carried over from the original: Specialization, Player name, Guild, Learned item (general), Unique and Loot won filters,
  LibSink output, and the "multiple popups" option (it modified Blizzard tables).

## Files

`Locale.lua` (en/fr) · `Core.lua` (API, profiles, commands) · `Share.lua` (profile and rule export / import) · `Items.lua` (item data, async cache, tooltip reading) · `Stats.lua` (stat score) ·
`Filters.lua` (conditions) · `Engine.lua` (rules, rolls, journal, test) · `Rolls.lua` (group rolls: choices, rolls, winner) · `UI.lua` (window) · `LootBars.lua` (roll bars) · `Minimap.lua` (minimap button).
No dependencies (no Ace3). Lua 5.1 only.
