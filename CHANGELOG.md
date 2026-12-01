# Changelog

Changes in this fork of [FruitPlates](https://github.com/Fruitdealer1337/FruitPlates) by Fruitdealer1337.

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
