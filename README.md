# FruitPlates

> **This is an unofficial fork.** FruitPlates is made by [Fruitdealer1337](https://github.com/Fruitdealer1337/FruitPlates), and the addon is theirs. This fork is FruitPlates 1.0.0 with a few changes: less work per frame when many plates are on screen, a highlight on the plate under the cursor and a colour for the rounded border. Report problems with this fork [here](https://github.com/zxxdev/FruitPlates/issues), not to the original author.
>
> What it changes, in short (all of it in [CHANGELOG.md](CHANGELOG.md)):
>
> - A unit's GUID is found by name in one step, instead of walking every unit seen in the zone.
> - A cast bar keeps a cast in progress instead of rebuilding it on every refresh.
> - The target glow is sent to the client only when it changes.
> - Earth Shield (every rank) and Sacred Shield as priority buffs.
> - The plate under the cursor is highlighted, in one of four styles (General).
> - The plate's border can be coloured per plate type, in every style: the gold of the Rounded styles or the black line of Classic (Border Color, under Nameplate Style).
>
> Download this fork from its [releases](https://github.com/zxxdev/FruitPlates/releases/latest). The original repository has no license. This fork credits its author, and it will take its downloads down if they ask.

**Standalone nameplate addon for World of Warcraft 3.3.5a / WotLK.**

Built primarily for arena and PvP, with a focus on clean visuals, reliable information, customization and lightweight performance.

No awesomeWotLK or external dependencies required.

[Download FruitPlates](https://github.com/Fruitdealer1337/FruitPlates/releases/latest)

<img src="gif-media/arenashowcase1.gif" alt="FruitPlates nameplates in live arena" width="320">   <img src="gif-media/arenshowcase2.gif" alt="FruitPlates nameplates in live arena2" width="320">

---

## Nameplates

Customize enemy players, friendly players, NPCs and pets independently.

Choose between Classic, Rounded and Rounded with Shadow styles, alongside various healthbar textures, class icons, health text formats and target highlights.

<img src="gif-media/rounded.png" alt="FruitPlates Rounded" width="300">   <img src="gif-media/classic.png" alt="FruitPlates Classic" width="300">

## Buffs & Debuffs

FruitPlates comes with over 300 preconfigured spell IDs and a fully customizable in-game Aura Manager.

- Four independent enemy aura groups
- Dedicated friendly Aura Manager
- Spell search by name or ID, including multiple ranks
- Custom priorities, outlines and glows
- Independent blacklists and layout settings

No more editing Lua files. Simply click an aura group in the configuration preview to customize it.

<img src="gif-media/aura_managed.png" alt="FruitPlates Aura Manager" width="750">

## Castbars

Track enemy arena castbars without targeting the enemy, including interrupted casts, canceled casts and uninterruptible spells.


<table>
  <tr>
    <td align="center"><strong>Interrupted</strong></td>
    <td align="center"><strong>Do Not Kick</strong></td>
    <td align="center"><strong>Canceled</strong></td>
  </tr>
  <tr>
    <td><img src="gif-media/interrupt.gif" alt="Interrupted castbar" width="200"></td>
    <td><img src="gif-media/donotkick.gif" alt="Do not kick castbar" width="200"></td>
    <td><img src="gif-media/canceled.gif" alt="Canceled castbar" width="200"></td>
  </tr>
</table>


## Totems

Display selected totems as customizable icons or traditional nameplates.

In arenas, supported totems can also display predicted tick timers through animated swipes, decimal countdowns and pulse effects.

Know when the next Tremor, Cleansing or Earthbind tick is expected.

<img src="gif-media/totem_animation.gif" alt="FruitPlates Totems" width="150">

## Absorption

FruitPlates brings a modern-style absorption overlay to the 3.3.5a client.

Since WotLK does not expose exact remaining absorption values, FruitPlates estimates them using spell coefficients, talent and glyph modifiers, and spell power data collected from Warmane's Season 8 arena ladder.

The initial research covered 166 characters, with 120 profiles.

Shield applications, absorbed damage and overlapping effects are then tracked through the combat log to estimate remaining absorption in real time.

The values are estimates, not exact server-side amounts. No live Armory requests or external dependencies are required.

<img src="gif-media/absorption.gif" alt="FruitPlates absorption" width="300">

## Configuration

Every major visual feature can be customized directly in-game.

The resizable configuration window includes live nameplate previews, interactive aura groups and animated totem previews, allowing you to see your changes without entering combat.

Open the configuration with `/fp`.

<img src="gif-media/gui.gif" alt="FruitPlates configuration GUI" width="750">


---

## Installation

1. Download the latest release.
2. Extract FruitPlates into `Interface/AddOns/`.
3. Restart the game or reload your UI.
4. Type `/fp` to open the configuration.

**Updating?** Replace the old addon folder and keep your SavedVariables.

## Compatibility

Designed for WoW 3.3.5a, primarily Warmane.

FruitPlates also supports battlegrounds, duels and open-world gameplay, although some tracking features are arena-exclusive due to the limitations of the original client.

When a unit cannot be reliably identified, FruitPlates prefers missing information over incorrect information.

## Special thanks

**Asuri**  for his enormous support throughout the project, providing textures, class icons, ideas, testing and the inspiration behind several features.

And everyone who has been testing FruitPlates throughout its beta.
