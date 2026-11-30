# FruitPlates

> **This is an unofficial fork.** FruitPlates is made by [Fruitdealer1337](https://github.com/Fruitdealer1337/FruitPlates), and the addon is theirs. This fork, based on 0.9.8d-beta, adds personal changes and does less work per frame when many plates are on screen. Report problems with this fork [here](https://github.com/zxxdev/FruitPlates/issues), not to the original author.
>
> What it changes, in short (all of it in [CHANGELOG.md](CHANGELOG.md)):
>
> - Highlight on the plate under the cursor, and fade on every plate except your target.
> - A larger, adjustable click area, so plates stacked underneath can be clicked.
> - Up to four icons in the right priority slot; Earth Shield and Sacred Shield as priority buffs; snares grouped by strength.
> - Less work per frame in crowded places, and `/fp perf` and `/fp cpu` to measure it in game.
>
> The original repository has no license. This fork credits its author, and it will take its downloads down if they ask.

**FruitPlates** is a standalone nameplate addon for **World of Warcraft 3.3.5a / WotLK**, built mainly around arena and PvP enviroment.

In arenas, FruitPlates can show **enemy cast bars, buffs, debuffs, and priority auras without requiring you to target that enemy**. The addon uses trusted arena unit paths where available, so important information can stay visible while you play normally.

This project is heavily arena oriented, but also works smoothly in the open world, battlegrounds, duels, cities, and general gameplay.

It focuses on clean visuals, useful information, and performance friendly nameplate handling without relying on awesomewotlk and its APIs.

### **!!! IF YOU CUSTOMIZED YOUR AuraPriorityData.lua MAKE SURE TO BACK IT UP AND COPY IT BACK WITH EACH UPDATE !!!**

---

## Preview

### Nameplates in live arena

<img src="gif-media/arenashowcase.gif" alt="FruitPlates nameplates in live arena" width="450">

### Buffs & debuffs

<img src="gif-media/Auras.gif" alt="FruitPlates buffs and debuffs" width="280">

### Cast bars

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

### Configuration

<img src="gif-media/gui.gif" alt="FruitPlates configuration GUI" width="600">

---

## Main Features

- Custom enemy, friendly, NPC, and pet nameplates
- Arena focused enemy nameplates
- **Arena cast bars without targeting the enemy**
- **Arena aura tracking without targeting the enemy**
- Enemy and friendly buffs/debuffs
- Aura priority system
- Friendly aura tracking
- Cast bar test mode
- Aura test modes
- Class icons and raid icons
- Target highlight
- Totem handling with clickable totem icons
- Pet handling for arena pets, party/raid pets
- Multiple healthbar textures - only basic ones, will add REAL TEXTURES later
- Fully configurable GUI
- Lightweight runtime behavior

---


## Arena and World Support

FruitPlates was built primarily for **3.3.5a arena gameplay**, where it can use known arena unit tokens such as `arena1-5` and `arenapet1-5` to show enemy cast bars, buffs, debuffs, priority auras, and arena pet information without requiring you to target that enemy.

The addon also works in the open world, battlegrounds, duels, cities, and general gameplay. Enemy players, friendly players, NPCs, pets, totems, and duel targets are supported, but some information is limited by the old 3.3.5a client.

When a unit cannot be reliably identified through arena, party/raid, target, mouseover, or pet tokens, FruitPlates avoids guessing. It is designed to prefer missing information over showing the wrong class, icon, castbar, or aura state on another plate.


---

## Installation

1. Download the latest release.
2. Extract the folder.
3. Place `FruitPlates` into:

```text
World of Warcraft/Interface/AddOns/
```

4. Restart the game or reload your UI.
5. Open the GUI with:

```text
/fp
```

You can also open FruitPlates from:

```text
Interface → AddOns → FruitPlates
```

If you used an older early test build, delete old SavedVariables before testing.

---

## Status

FruitPlates is currently in **beta**.

The addon is stable enough for public testing, but bugs may still exist.

Please report:

- Lua errors
- wrong nameplate identity
- castbars not showing
- aura display issues
- pet/totem weirdness
- frame drops or stutters
- GUI clipping or broken settings

This build still has a lot of debug tools implemented such as:

- /fp debug - toggle debug output
- /fp perf - show performance/debug counters
- /fp rescan - force a nameplate rescan 

---
## SPECIAL BIG THANKS TO

**Asuri** 

for his enormous support and help since early stages of this project. From providing textures, class icons to simply brainstorming and bouncing off ideas and features to implement including testing and feedback. 

Make sure to follow him across all of his platforms! He's an invaluable 3.3.5a creator! 

[![Twitch](https://img.shields.io/badge/Twitch-%236441A5.svg?logo=twitch&logoColor=white)](https://www.twitch.tv/AsuriTV) [![Discord](https://img.shields.io/badge/Discord-%237289DA.svg?logo=discord&logoColor=white)](https://discord.gg/fkQDxPunG4) [![YouTube](https://img.shields.io/badge/YouTube-%23FF0000.svg?logo=YouTube&logoColor=white)](https://www.youtube.com/@AsuriTV)


**exzu** 

for his help with testing, feedback, ideas and third party source materials to base my project on. Eventhough most of his ideas were: "hey bro can u add this", "hey bro this is dogsh*t" <3
