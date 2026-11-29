# Extended Overlay

**Always see your health and mana, energy or rage on the default player and target frames, and how much bag space you have left. No hovering needed.**

> **Formerly AlwaysOnDisplay.** The addon has a new name and now also shows your bag space. Because of the new name, your settings start from the defaults once. Type **/eo** to set them up again.

![Player frame with health, a 605 absorb shield and mana always visible](SCREENSHOT_URL)

*Health with an active shield (`1815 +605 / 1815`) and mana, shown all the time without hovering.*

Extended Overlay writes the numbers directly on Blizzard's own unit frames and keeps them there. You don't need a new UI, there's nothing to set up, and the frames look just like before, only with the values always showing.

## Features

- **Always-visible values** on the four default bars: player health, player resource, target health and target resource. Turn each one on or off separately.
- **Every resource type:** mana, energy and rage. It switches automatically when a druid changes form, and energy and rage update with every tick.
- **Shield amount:** absorb shields show up next to your current health, like **1815 +605 / 1815**. The amount disappears when the shield breaks.
- **Four text formats:**
  - `1234 / 2000` (default)
  - `1234` (current value only)
  - `1234 / 2000 (62%)`
  - `62%`
- **Short numbers** (optional): `12.3k`, `1.5m`.
- **Bag space:** free / total slots on your backpack button (all your bags together, like **12/36**) and on your reagent bag. The counter turns red when your bags are full. Each one can be turned off.
- **Minimap button** and an entry in the minimap's **AddOns** menu, both of which open the settings. You can drag the button around the minimap or hide it.
- **Lightweight:** no libraries and no extra frames. It only updates when a value actually changes.

## Settings

Open them with the minimap button, from **Options → AddOns → Extended Overlay**, or by typing **/eo**. Health options are on the **Health** tab and bag options on the **Bags** tab.

| Option | Default |
|---|---|
| **Health tab** | |
| Player health / Player resource | On |
| Target health / Target resource | On |
| Text format | `1234 / 2000` |
| Short numbers | On |
| Show shield amount | On |
| **Bags tab** | |
| Bag space | On |
| Reagent bag space | On |
| **Main page** | |
| Show minimap button | On |

## Commands

- **/eo**: open the settings
- **/eo minimap**: show or hide the minimap button
- **/eo reset**: restore the default settings
- **/eo debug**: print diagnostic information to include in bug reports

## Good to know

- **Enemy health shows as a percentage** (for example `45%`). On WoW Forever's Classic-style servers, the game only gives a percentage for enemy health, not real numbers. Party members, raid members and you show full values.
- **Built for WoW Forever's protected values.** The game protects some health and power numbers (often in combat), and addons can't calculate with them. Extended Overlay only displays these values and never does math on them. If a bar can't be shown, the addon hands it back to the game's own text, so a bar is never left blank.
- **Works with the default unit frames and bag bar.** If another addon replaces the player or target frame or the bag buttons, Extended Overlay has nothing to draw on there.

## Feedback and source code

Found a bug or have an idea? Open an issue on [GitHub](https://github.com/4perbio/ExtendedOverlay/issues). Please include the output of **/eo debug**. The source code, the full changelog and every release are on [GitHub](https://github.com/4perbio/ExtendedOverlay).
