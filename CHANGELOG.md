# PassLoot Forever

## 5.3.1

- The drop-down lists that scroll (the list of conditions, item types...) now have a **scrollbar**: you can see that there is more below, drag the bar, or click above or below it to move one page. The mouse wheel still works.

## 5.3.0

- **Share one rule**: an **Export** button next to the rule name gives a text with that rule (name, actions, conditions), to copy and send.
- **Import rules**: an **Import** button under the rule list. Paste the text of a rule, or of a whole profile (all its rules), and its rules are **added at the end of your current profile, disabled**: check them, then tick their box. Your other rules are not changed. A chat message tells how many rules were imported.
- A rule text pasted in an older version of the addon is refused with "This export comes from a newer version of PassLoot Forever"; a rule text pasted in the profile import of the Options tab says to use the Rules tab.
- **Usable by my class**: **rogues can use one-handed axes** in WoW Forever; the addon still had the Classic weapon list and counted them as "Never". Druids no longer count polearms as usable (only warriors, paladins and hunters use them).
- The help of the **Instance type** condition lists the places it knows (battleground, arena...) and explains how to override your other rules there; the guides have a short "different rules in battlegrounds" example. "Scenario" is no longer in its list (there are no scenarios in WoW Forever).

## 5.2.2

- **Camera / mouse fix** (roll bars): with the roll bars on, an invisible area grew above the action bars with every loot roll and caught the mouse (camera, targeting) until a /reload. The game's roll window was hidden in a way that left it in the game's roll container, which kept growing. The bars now leave the game's window open but invisible and click-through, so the game closes it normally at the end of each roll.
- The roll bars themselves only take the mouse on the item icon and the four choices: anywhere else on a bar, a click or a right-click drag to turn the camera goes to the game. Hover the icon for the item tooltip, right-click it to hide the bar.
- Closing the PassLoot window now also closes a list left open in it (its invisible click catcher could swallow clicks until the next left click), and a text box of the window never keeps the keyboard once the window is closed.

## 5.2.1

- New condition **Item ID**: a rule for one precise item (or a few: add the condition several times, any of them is enough). Type the ID, Shift + click an item, or drop it from your bags on the box; the item name shows next to the ID as soon as it is valid.
- Item type list: a short note after "Trade Goods - Parts" (engineering parts; "Éléments" in French, easy to mix up with "Élémentaire") and "Trade Goods - Elemental" (fire, water, air, earth...).
- Test tab: a new line shows the item's **type** exactly as written in the "Item type" list (for instance where gems such as Tigerseye are) and its **ID**.

## 5.2.0

- **Roll bars** (optional, off by default: Options tab, "Roll bars" column). One bar per item rolled in your group, **in place of the game's roll window**:
  - the item (tooltip on hover, Shift + click to link it, right-click to hide the bar), what PassLoot rolled and which rule decided, and the time left;
  - the four choices with the **number of players** behind each; hover a choice to see their names in class colours and their roll;
  - click a choice to roll it. Choices you can click are in colour, the others are greyed out; the game's "this item will bind" confirmations stay as they are;
  - once the roll is over, the **winner** with their choice and roll, "You won" or "Everyone passed", and a small cross to close the bar;
  - the game's roll window comes back for an item whose bar you hide before choosing, or if you turn the bars off.
- Roll bar settings: show them for automatic rolls too (on by default), **how long the result stays on screen** (0 to 30 seconds, 8 by default) and position ("Move the bars").
- New commands: `/plf bars` (show or hide the roll bars), `/plf bars move`, `/plf rolls` (the last group rolls seen: who chose what, winner).
- On WoW Forever, automatic rolls are now confirmed by the game's own chat line ("You have selected..."), as intended.
- `/plf debug` also keeps a log of group rolls in the saved variables, to help with bug reports.

## 5.1.3

- **Class books fixed**: a book, codex or tome for another class (such as "Book: Gift of the Wild II" for a druid) no longer counts as "Not learned yet, my profession", so a rule can no longer roll Need on it. The addon now reads the "Classes:" line of the book: another class means "Not my profession", and if the line cannot be read, recipe conditions do not match (you keep the roll).
- The "Classes:" line is read more reliably on French clients (non-breaking spaces), which also helps the "Usable by my class" condition.

## 5.1.2

- **Choose the chat window** where PassLoot messages appear (Options tab, "Show messages in"), saved per character, like in the original PassLoot. Falls back to the main chat window if that window is closed.
- **Rolls are checked**: the addon waits for the game to confirm each automatic roll before announcing it, tries once more if needed, and warns you in red if the game did not take it (useful with interface addons such as RealUI). A short delay before deciding gives the game time to load the item.
- **Known recipes are detected reliably** on WoW Forever, whose recipe tooltips show the crafted item first: no more Need on a recipe you already know. If the tooltip cannot be read, recipe conditions do not match (you keep the roll).
- Item type: **Armor - Miscellaneous** now also covers cloaks (no longer in Cloth), along with necklaces, rings and trinkets; the list says so.
- Test tab: a "Recipe" line shows whether the recipe is already learned and for your profession.
- New command `/plf tip <item>`: shows the item tooltip as the addon reads it, for bug reports.

## 5.1.1

- First stable release, after a week of beta testing. Same features as 5.1.0, no code changes.

## 5.1.0 (beta)

- New condition **Stat score gain vs equipped**: compares a drop with the gear it would replace, stat by stat, with weights per class and spec. Pick your spec with the **Score** button of the Test tab.
- The Test tab shows the stat score of the item, the score of your equipped item and the detail of each stat.
- `/plf diag` checks that the game can read item stats.
- Layout fixes for larger fonts and some resolutions: option rows no longer overlap, cut texts end with "..." and show in full in a tooltip, 1-pixel borders no longer disappear.

## 5.0.7 (beta)

- First public release: complete remake of PassLoot for WoW Forever (interface 16001), with a brand new interface.
- Rules with conditions, Test tab, profiles with export / import, journal, minimap button, English and French.
