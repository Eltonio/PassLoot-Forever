# PassLoot Forever - User Guide

English | [Français](MODE_EMPLOI.md)

PassLoot Forever rolls Need, Disenchant, Greed or Pass **for you** when an item drops in a group,
following rules that you write once. A problem, an idea? Let me know!

## 1. Installation

1. Close the game.
2. Unzip the archive and copy the **PassLootForever** folder into the **AddOns** folder of your WoW Forever client
   (where your other addons are).
3. Start the game. On the character selection screen, check that "PassLoot Forever" is ticked in the addon list.

## 2. First launch: do this first

1. Type **/plf diag** in the chat. The addon checks that the loot-roll functions exist on your client.
   If a line is red ("missing"), take a screenshot and send it to me: it is the most useful thing for me.
2. To see any errors, type **/console scriptErrors 1** (set it back to 0 afterwards if the error windows bother you).
3. Type **/plf** to open the window. The addon is also available through **Options > AddOns tab > PassLoot Forever** or the **minimap button** (left-click).

The addon is in English by default, and fully translated into French on French (frFR) clients.

## 3. Create your first rule (2 minutes)

Example: **automatically pass on all grey and white items.**

1. **Rules** tab, **New rule** button. Type a name, for example "Pass on grey and white".
2. Under **Action**, click **Pass** (the button turns gold).
3. Click **+ Add a condition**, choose **Quality**, then pick **Poor** in the list.
4. Add a second **Quality** condition and pick **Common**.
5. That's it: the rule applies to items of Poor **or** Common quality.

A few things to remember:

- **Several actions** can be selected: the addon uses the first one the game offers, in the order
  Need, then Disenchant, then Greed, then Pass. No action selected = you roll by hand.
- **Several conditions of the same type** (two "Quality"): any one of them is enough (**OR**).
  **Different types** (Quality + Item level): all of them must be true (**AND**).
- **Include / Exclude**: "Exclude" means "unless this condition is true".
- **Rule order**: rules are read from top to bottom, **the first one that matches decides**. Put specific rules
  at the top and general rules at the bottom (Move up / Move down buttons).
- The box on the left of each rule enables or disables it. Five example rules are provided, disabled.
- A rule **without conditions applies to every item**: a red warning is shown.
- To target **one precise item**, use the **Item ID** condition: type its ID, Shift + click the item while the box is selected,
  or drop it from your bags. The item name shows in brackets as soon as the ID is valid.
  Add the condition several times to target several items (any one of them is enough).

### Examples: recipes

Two ready-made rules are provided (disabled) in the **Rules** tab, and you can build them yourself:

- **Need on recipes I have not learned**: one **Recipe status** condition = *Not learned yet, my profession*.
- **Pass on recipes I know or that are not for my professions**: two **Recipe status** conditions, *Already learned* **or** *Not my profession* (one is enough).

Recipe status only applies to recipes: there is no need to add "Item type = Recipe" (you can if you prefer).
In "Item type", **Armor - Miscellaneous** covers necklaces, cloaks, rings and trinkets (cloaks are not in "Cloth").
**Trade Goods - Parts** holds engineering parts (bolts, tubes...), and **Trade Goods - Elemental** holds elemental reagents (Elemental Fire, Essence of Water...).
Gems such as Tigerseye are in **Trade Goods**. To find where an item is, test it in the **Test** tab: the "Item type" line gives the exact entry of the list.
The addon reads what the game displays on the item ("Already known") and compares it with your professions. It does not look at your profession skill:
a recipe for your profession that is too hard for you right now still counts as "not learned yet, my profession".
Class books ("Book" type: book, codex, tome...) count as being for your profession only if your class can learn them: the addon reads their "Classes:" line, and a book for another class counts as "not my profession".

### Example: different rules in battlegrounds

To roll differently in one kind of place (battlegrounds, raids...), create a rule with the **Instance type** condition
(= *Battleground*, for example) and the action you want there, then move it to **the top of the list** with **Move up**:
as the first rule that matches decides, it goes before all your other rules in that place, and they still apply everywhere else.
No action selected = you roll by hand there.

### The stat score: "is it better than my gear?"

The **Stat score gain vs equipped** condition compares the dropped item with what you wear in the same slot,
**stat by stat**, not just by item level. Each stat has a weight for your class and spec
(for an Arms warrior: Strength ×1, Stamina ×0.25, weapon DPS ×3...). The addon adds up "value × weight"
for both items and gives the difference in percent.

- Pick your spec with the **Score** button of the **Test** tab (remembered per character).
- Example rule: **Usable by my class** = *Yes, right now* + **Stat score gain vs equipped** > *10 %* → Need.
- An empty slot always counts as an upgrade. Rings and trinkets: compared with the weaker of the two.
  Two-handed weapon: compared with main hand + off hand.
- Enchants on your gear and special effects ("Equip: ...") are not counted: check your rules in the **Test** tab,
  which shows the score and the detail of each stat.

![Rules tab: the rule list on the left, the selected rule on the right (actions and conditions).](screenshots/rules-en.jpg)

## 4. Test without risk

Before relying on a rule, open the **Test** tab, **Shift + click** an item
(in your bags, on your character, on a chat link...) just like you would to put it in chat, or **drag it** onto the input box:
the test runs right away. You can also type its ID, then click **Test**. The addon tells you which rule would match, why the others do not match,
and what would be rolled, **without rolling anything for real**.
It also shows the item **type** (as written in the "Item type" list) and its **ID**.
Same thing in chat: `/plf test <link>` (open the window with `/plf`, or via **Options > AddOns tab > PassLoot Forever**, or the minimap button).

![Test tab: Shift + click an item, the result shows up right away.](screenshots/test-en.jpg)

## 5. The other tabs

- **Options**: profiles (one per character, with New / Duplicate / Delete / Export / Import), quiet mode (no chat message),
  window scale, minimap button (show / hide), message texts, and **Show messages in**: the chat tab where PassLoot
  messages appear (saved per character). The two "Auto-confirm" boxes (bind-on-pickup and disenchant)
  are **unticked by default**: tick them only if you are sure of your rules.
- **Sharing a profile** (Options tab): **Export** shows a text that is already selected; press **Ctrl+C**
  and send it to a friend (Discord, text file...). To get it back: **Import**, paste the text with **Ctrl+V**,
  click **Import** and pick a name. A **new profile** is created and selected: your existing profiles
  are never changed. Also handy to keep a backup of your rules.
- **Sharing one rule** (Rules tab): the **Export** button next to the rule name gives the text of that rule, to copy
  in the same way. To add it: **Import** under the rule list, paste the text, click **Import**. The rule is added
  **at the end of your current profile, disabled**: check it, then tick its box to use it. This Import also accepts
  the text of a whole profile: all its rules are added to yours, disabled, without creating a new profile.
- **Journal**: the latest automatic rolls of the session, with the rule that decided. Hover an item to see it.
- **Roll bars** (Options tab, right-hand column): see the next part.

![Options tab: profiles (with Export / Import), settings, roll bars and chat messages.](screenshots/options-en.jpg)

## 6. Roll bars

An option to turn on in the **Options** tab, **Roll bars** column: **Show custom roll bars** (off by default).
A bar then shows up for each item rolled in your group, **in place of** the game's roll window:

- **the item icon**: hover it for the item tooltip, **Shift + click** to link it in chat, **right-click** to hide the bar.
  The rest of the bar lets clicks through to the game (camera, targeting): only the icon and the four choices react to the mouse;
- **what PassLoot rolled** and the rule that decided ("you decide" if the rule leaves it to you), or your choice once made;
  then the **time left**;
- **the four choices** (Need, Greed, Disenchant, Pass) with the **number of players** behind each. Hover a choice to see
  their names in class colours, with their roll once it is made. **A choice in colour can be clicked** to roll it;
  a greyed-out choice can no longer be picked (you already chose, or the roll is over); a dark choice is not offered by the game
  (its tooltip says why);
- **once the roll is over**: the winner with their choice and roll ("Winner: Morvan (Need, 87)"), "You won" or
  "Everyone passed.". A small cross closes the bar right away.

The settings, in the same column:

- **Also for automatic rolls** (on by default): untick it to only see the items PassLoot leaves to you.
- **Result shown**: how long a bar stays on screen once its roll is over, from 0 (it goes at once) to 30 seconds
  (8 by default). **Shift + click** on − or +: 5 seconds at a time.
- **Move the bars** (or `/plf bars move`): a title bar shows up; drag it, then click **Lock**.

The game's roll window comes back for an item whose bar you hide before choosing, and for every roll still open if you
turn the bars off. When you roll by clicking a bar, the game's confirmations ("this item will bind...") show up as usual:
they are never confirmed automatically for these clicks.

![Roll bars: the number of players behind each choice, then the winner with their roll (screenshot from a French client).](screenshots/barres.jpg)

## 7. Commands

| Command | Effect |
|---|---|
| `/plf` | open or close the window (also via **Options > AddOns tab > PassLoot Forever** or the minimap button) |
| `/plf minimap` | show or hide the minimap button |
| `/plf on`, `/plf off` | enable or disable the addon (master switch) |
| `/plf test <link or ID>` | see what would be rolled |
| `/plf profile <name>` | switch profile |
| `/plf diag` | check the functions available on your client |
| `/plf bars` | show or hide the roll bars |
| `/plf bars move` | move the roll bars |
| `/plf rolls` | the last group rolls of the session (who chose what, winner) |
| `/plf tip <item>` | show the item tooltip as the addon reads it (useful to report a problem) |
| `/plf debug` | show debug messages, and keep a log of group rolls (useful to report a problem) |

If in doubt in the middle of a dungeon: **/plf off** and you are back in control immediately (or untick "Addon enabled" in the window, opened with **Options > AddOns tab > PassLoot Forever** or the minimap button).

## 8. What to report to me

- A roll that does not happen, or a wrong choice: send the item link, the rule concerned and the result of
  the **Test** tab.
- A red error message: a full screenshot.
- A display problem (cut-off text, a button that does not respond): a screenshot and your screen size.
- The result of **/plf diag**.
- A problem with the roll bars (wrong winner, empty counts...): type **/plf debug**, play a few rolls in a group,
  then send me the file `PassLootForever.lua` from the game's `WTF/Account/<your account>/SavedVariables` folder.
  Type **/plf debug** again afterwards to stop it.

## Good to know

- **Usable by my class** takes into account the armor and weapons your class can wear, your level, and the class
  restrictions that the game writes in red on the item ("Classes: ...").
- When a piece of information cannot be read (item not loaded yet, for example), the conditions concerned **do not match**:
  the addon never guesses, and you keep control of the roll.
- Every automatic roll is **checked**: the PassLoot message only appears once the game has confirmed the roll. If the game
  does not confirm it, the addon tries once more, then shows a red warning: check the roll window then.
- The minimap button can be dragged around the minimap; hide it in the **Options** tab or with `/plf minimap`.
- Old rules from the original PassLoot addon are not imported.

---
PassLoot Forever, by **Doel**. Based on PassLoot, by nebula169. Original addon on CurseForge: <https://www.curseforge.com/wow/addons/pass-loot>.
