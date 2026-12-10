# Changelog

Changes in this fork of [FruitPlates](https://github.com/Fruitdealer1337/FruitPlates) by Fruitdealer1337.

## 1.0.1-fork.1

Based on the author's FruitPlates 1.0.1 (v1.0.1).

### Added

- From the author's 1.0.1: a Visibility choice in Health Text Settings, to show the health text on all plates, on your current target only, or not at all. Every plate type starts on All Nameplates, so saved profiles look the same as before.
- From the author's 1.0.1: the Texture choices show a preview of each statusbar in a scrolling list.
- The author's Help & Support page in `/fp`, from v1.0.0-FAQ: frequently asked questions and the author's contact fields, unchanged.

### Fixed

- Same-named plates no longer flicker between target and non-target styling while you hold a target, totem plates included. 0.9.8d-fork.1 had fixed it, but the fix was lost with 1.0.0. While you hold a target the client dims every other plate and leaves the target at full alpha; the addon now puts plates back to full with 0.99, and never takes a 0.99 it reads back for the client's own full alpha. The totem icons and the plate layout write it the same way.
- Every rank of a listed aura shows. The list names one rank per spell, often rank 1, and the client reports the rank that was cast, so a level 80 Frostbolt (42842), Polymorph or Frost Shock cast by someone else showed nothing. An aura whose ID has no rule now takes the rule of a listed spell with the same name. Rules set for an exact ID still win, and a spell hidden or removed in the aura manager lends its rule to no other rank.

### Changed

- Listed in a "Zxx" group by addon managers that read `## X-Part-Of` from the .toc, such as ACP. The folder and the saved settings keep their names.

## 1.0.0-fork.1

Based on FruitPlates 1.0.0, as of the author's v1.0.0-AuraHotfix. The folder and the saved variables keep their names. Coming from 0.9.8d-fork.1, check your settings after updating: 1.0.0 reorganised them.

### Added

- Highlight on the plate under the cursor, carried over from 0.9.8d-fork.1, in the same four styles: Blizzard highlight, selection box, outline glow or brighter bar (General; on by default). The client's own highlight region is now kept shown and invisible instead of hidden, so it keeps telling which plate the cursor is on. Your target's plate is highlighted too when the client sets no mouseover unit for it, which it often does.
- A click area measured from what the plate draws: from the border above the healthbar to the bottom of the cast bar's slot, borders and the gap between the bars included, and sideways to the outer edge of the wider bar. With the 1.0.0 click area, a plate above or behind took the hover from the one under the cursor, your target's included.
- Click Area Padding and Plate Hit Height (General), carried over from 0.9.8d-fork.1: extra room around that area and under it. Plate Hit Height now defaults to 0, which ends the click area where the plate is drawn: room under a plate takes the hover from the plate below it. Saved values from 0.9.8d-fork.1 are read again, except its old default of 28, which every profile saved whether picked or not: it is set to 0 once, on the first load of this version.
- Include Name in Click Area (General; off by default): the name above the bar can be hovered and clicked too. The client keeps the top of the click area fixed, so the plate moves down by the name's height.
- Border Color, under Nameplate Style on each healthbar tab: the colour of the plate's border, per plate type and per style, so switching style keeps each one. Until a colour is picked each style keeps its original border, the gold art of Rounded and Rounded with Shadow or the black line of Classic, and cancelling the picker, picking that colour again or the Default button next to the RGB boxes keeps or brings it back. On the Rounded styles any other colour, white included, shows as itself, on a white copy of the border art (made by `tools/grey-border.py`). The castbar follows its healthbar. It is sent to the client only when it changes.
- Earth Shield (every rank) and the Sacred Shield buff as priority buffs. 1.0.0 lists only the Sacred Shield proc. The in-game aura manager can still move or hide them.

### Changed

- Less work per frame with many plates on screen:
  - Looking up a GUID by name no longer walks every unit seen in the zone.
  - Plate names are cleaned once and remembered.
  - A cast bar keeps a cast in progress instead of rebuilding it on every refresh. The "do not kick" buffs are re-checked five times a second.
  - The target glow and its frame are sent to the client only when they change.
- An interrupt lockout is cleared once, when the unit starts a new cast.

### Not carried over from 0.9.8d-fork.1

1.0.0 rewrote most of the addon, so each earlier change was checked against it:

- 1.0.0 does these in its own way: the fade on every plate except your target, priority icons (up to six per group, configurable), and looking up an interrupt only when a cast stops.
- Dropped: Plate Update Rate, snares grouped by strength, `/fp perfdeep`, `/fp cpu` and the rest of the first performance pass. 1.0.0 spreads the per-plate work its own way, with a fixed interval and a budget per frame.

## 0.9.8d-fork.1

Based on FruitPlates 0.9.8d-beta. Your settings carry over: the folder and the saved variables keep their names.

### Added

- Highlight on the plate under the cursor, in four styles: Blizzard highlight, selection box, outline glow or brighter bar (General; on by default).
- Fade every plate except your target, with its own alpha (General; on by default).
- Click Area Padding and Plate Hit Height (General): the click area covers the whole bar, and plates stacked underneath can be reached.
- Plate Update Rate (General): redraw the plates every frame, every 2nd frame (default) or every 3rd.
- Up to four icons in the right priority slot (was two).
- Earth Shield (every rank) and Sacred Shield as priority buffs.
- Snares grouped by strength: blue when 50% or more, so yours will not land; teal when weaker.
- `/fp perf`, `/fp perfdeep` and `/fp cpu` measure the addon in game, in milliseconds per frame.
- Tests (busted) and luacheck, run in CI on every pull request.

### Fixed

- Priority auras missed every rank but the one in the list (Cone of Cold, Hamstring): they now match by spell name, in any client language.
- Same-named mobs flickered between target and non-target styling while you held a target.
- In crowds, auras, names and identity on the plates at the back of the list could lag behind by seconds.
- The cooldown swipe on short crowd control stuttered; it now moves every frame.

### Changed

- Less work per frame with many plates on screen:
  - Looking up a GUID by name no longer walks every unit seen in the session, so a long session in a city no longer gets slower.
  - The mouseover highlight only searches the plates when the cursor is on a unit.
  - A cast bar keeps a cast in progress instead of rebuilding it on every refresh.
  - Glows, highlight frames, timers and texts are sent to the client only when they change.
- An interrupt lockout is cleared once, when the unit starts a new cast.
