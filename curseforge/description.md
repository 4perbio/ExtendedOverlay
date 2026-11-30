# Extended Overlay

**The numbers you need, always on screen. Extended Overlay adds them to the game's own interface, so it looks just like before.**

> **Formerly AlwaysOnDisplay.** Same addon, new name, and now with optional bag space counters. Because of the name change, your settings start from the defaults once. Type **/eo** to set them up again.

## Health and resources

Your health and your mana, energy or rage are always shown as numbers on the player and target frames. You don't have to hover over the bars.

![Player frame with health, an absorb shield and mana always visible](HEALTH_SCREENSHOT_URL)

*Health with an active shield and mana, shown all the time.*

- Works on all four bars: player health, player resource, target health and target resource. Turn each one on or off.
- Shows **absorb shields** next to your health, like `1815 +605 / 1815`.
- Four formats: `1234 / 2000`, `1234`, `1234 / 2000 (62%)` or `62%`.
- Optional short numbers: `12.3k`, `1.5m`.
- Follows druid forms, and energy and rage update with every tick.

## Bag space

See how many free slots you have left without opening your bags.

![Backpack and reagent bag buttons showing free and total slots](BAGS_SCREENSHOT_URL)

*Free / total slots on the backpack and the reagent bag.*

- The **backpack** button counts the backpack and all your equipped bags together, like `12/36`.
- The **reagent bag** button shows its own count when you have one equipped.
- The number turns **red** when your bags are full.
- **Off by default:** turn each counter on in the **Bags** tab.

## Settings

Health and resource values work right away, and the bag counters are one click away. To change anything, click the minimap button, go to **Options → AddOns → Extended Overlay**, or type **/eo**. Options are split into a **Health** tab and a **Bags** tab.

## Commands

- **/eo**: open the settings
- **/eo minimap**: show or hide the minimap button
- **/eo reset**: restore the default settings
- **/eo debug**: print information to include in bug reports

## Good to know

- **Enemy health shows as a percentage**, like `45%`. WoW Forever's Classic-style servers only share the percentage for enemies. You and your party or raid members show full numbers.
- **Safe in combat.** The game protects some values in combat. Extended Overlay only displays them. If something can't be shown, the game's own text takes over, so nothing is ever left blank.
- **Made for the default interface.** If another addon replaces the unit frames or the bag buttons, Extended Overlay has nothing to draw on there.
- **Lightweight:** no libraries, and it only updates when something changes.

## Feedback

Found a bug or have an idea? Open an issue on [GitHub](https://github.com/4perbio/ExtendedOverlay/issues) and include the output of **/eo debug**. The source code and every release are on [GitHub](https://github.com/4perbio/ExtendedOverlay).
