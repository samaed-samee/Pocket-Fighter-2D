<div align="center">

<img src="assets/icon_512.png" alt="Pocket Fighter 2D Icon" width="128" />

# Pocket Fighter 2D — Arena Legends

**A fast-paced anime 2D fighting game for Android built with Godot 4.3 & GDScript 2.0.**

[![Version](https://img.shields.io/badge/release-v7.2.0-orange?style=for-the-badge)](https://github.com/samaed-samee/Pocket-Fighter-2D/releases/latest)
[![Engine](https://img.shields.io/badge/Godot-4.3-478CBF?style=for-the-badge&logo=godot-engine&logoColor=white)](https://godotengine.org/)
[![Platform](https://img.shields.io/badge/Platform-Android%20(1280×720)-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://github.com/samaed-samee/Pocket-Fighter-2D/releases/latest)
[![Architecture](https://img.shields.io/badge/ABI-arm64--v8a%20|%20armeabi--v7a-blueviolet?style=for-the-badge)]()

### [⬇️ Download Latest APK (v7.2.0)](https://github.com/samaed-samee/Pocket-Fighter-2D/releases/latest)

</div>

---

## Screenshots & Previews

### Live Gameplay
<p align="center">
  <img src="docs/gameplay.png" alt="Pocket Fighter 2D Gameplay" width="760" />
</p>

### Home Screen & App Icon
| Home Screen | App Icon (Square / Circle / Squircle) |
| :---: | :---: |
| <img src="docs/home_screen.png" alt="Home Screen" width="480" /> | <img src="docs/app_icon.png" alt="App Icon Preview" width="480" /> |

### Articulated Fighter Roster & Skeleton2D Poses
| All 9 Fighters | Skeleton2D Combat Poses |
| :---: | :---: |
| <img src="docs/roster_heads.png" alt="9 Fighter Roster" width="420" /> | <img src="docs/skeleton_poses.png" alt="Skeleton2D Poses" width="460" /> |

### 6 Auto-Switching Dynamic Arenas & Victory Power-Up UI
<p align="center">
  <img src="docs/arenas.png" alt="6 Dynamic Arenas" width="760" />
</p>
<p align="center">
  <img src="docs/victory_ui.png" alt="Victory UI Mockup" width="640" />
  <br />
  <sub><em>Victory / Power-Up draft mockup — inside Godot 4.3, stat badge pills render with translucent glowing StyleBoxFlat fills and smart word-wrapped descriptions.</em></sub>
</p>

---

## Key Features

- **9 Playable Anime Fighters** — `AZURE`, `CRIMSON`, `VERDANT`, `VOLT`, `VIOLET`, `GLACIER`, `TITAN`, `SOLARIS` (glowing halo), and final boss `ECLIPSE` (crimson void horns).
- **11-Part `Skeleton2D` + `Bone2D` Articulation** — Smooth procedural poses, spring-damper dynamic hair & sash physics (`HairBone` / `SashBone`), and exact boot-sole floor grounding (`FLOOR_Y`).
- **4-Hit WWE-Style Combo System** — Chain **`CLOTHESLINE` → `BIG BOOT` → `SPEAR!` → `POWERBOMB!`** finishers, mid-air **Diving Dropkick**, **Wall Bounce**, and smart blocking.
- **Super Power Gauge (`0–100%`)** — Charges during combat and passively; unleashes cinematic anime cut-in Supers with screen dim, radial speed lines, ground craters, and balanced Boss Super caps (no unfair one-shots!).
- **8 Escalating Levels Across 6 Dynamic Arenas** — Stages switch automatically with custom weather particles (embers, falling temple leaves, neon rain, snow, molten ash, void sparks) and smarter enemy AI at each tier.
- **Post-Victory Hero Power-Up System** — After clearing any stage, pick 1 of 3 sculpted upgrade cards (persistent via `user://save_progress.json`):
  - **STRIKE SURGE** (`+25% DMG`) — Boosts punches, kicks & WWE slams
  - **VITAL CORE** (`+35 MAX HP`) — Raises max HP & restores full life
  - **OVERDRIVE** (`+32% PWR`) — Stronger Super & faster recharge
  - **FLASH STEP** (`+16% SPD`) — Faster dashes, jumps & footwork
  - **SOUL SIPHON** (`18% HEAL`) — Heals HP from every landed strike
  - **THUNDER EDGE** (`+22% CRIT`) — Chance for massive 2x gold hits
- **Organic Non-Robotic Audio** — 11 custom WAV sound effects and looping arena background music with pitch variation and mute toggle.
- **Pro Mobile UI & Android Exit Dialog** — Metallic painted banners (`VICTORY`, `CHAMPION`, `DEFEAT`), slanted action buttons, responsive touch controls, adaptive Android icons, and hardware/gesture **Back** button interception (`EXIT GAME?` / mid-match paused `QUIT MATCH?`).

---

## Fighter Roster

| ID | Name | Title | Super Move | ATK | SPD | HP |
| :-: | :--- | :--- | :--- | :-: | :-: | :-: |
| `p1` | **AZURE** | Storm Striker | `STORM BREAKER` | 80 | 85 | 80 |
| `p2` | **CRIMSON** | Flame Brawler | `INFERNO SLAM` | 86 | 75 | 84 |
| `p3` | **VERDANT** | Gale Assassin | `JADE CYCLONE` | 78 | 96 | 76 |
| `p4` | **VOLT** | Thunder Monk | `THUNDER SPEAR` | 88 | 90 | 80 |
| `p5` | **VIOLET** | Shadow Phantom | `VOID SHATTER` | 84 | 95 | 78 |
| `p6` | **GLACIER** | Frost Sovereign | `ZERO TEMPEST` | 86 | 82 | 92 |
| `p7` | **TITAN** | Iron Berserker | `METEOR BOMB` | 98 | 70 | 98 |
| `p8` | **SOLARIS** | Sun Champion | `SOLAR NOVA` | 94 | 92 | 90 |
| `p9` | **ECLIPSE** | Void Emperor *(Boss)* | `FINAL ECLIPSE` | 100 | 96 | 100 |

---

## Levels & Arenas

| Level | Opponent | Arena | Difficulty | Weather |
| :-: | :--- | :--- | :-: | :--- |
| **1** | CRIMSON | Sunset Courtyard | ★☆☆☆☆ | Embers |
| **2** | VERDANT | Jade Bamboo Temple | ★★☆☆☆ | Leaves |
| **3** | VOLT | Violet Neon Storm | ★★★☆☆ | Neon Rain |
| **4** | VIOLET | Neon Shadow Arena | ★★★☆☆ | Neon Rain |
| **5** | GLACIER | Glacier Zenith | ★★★★☆ | Snow |
| **6** | TITAN | Molten Caldera | ★★★★☆ | Volcanic Ash |
| **7** | SOLARIS | Solar Throne | ★★★★★ | Golden Embers |
| **8** | **ECLIPSE (BOSS)** | Eclipse Boss Throne | ★★★★★ | Void Sparks |

---

## Controls

| Action | Android Touch UI | PC / Keyboard |
| :--- | :--- | :--- |
| **Move Left / Right** | Left / Right thumb buttons | `A` / `D` or `←` / `→` |
| **Jump** | Jump button | `W` or `↑` |
| **Attack / 4-Hit Combo** | Attack button (tap repeatedly) | `Space` or `J` |
| **Super Power** | Glowing `SUPER!` button (at 100%) | `K` or `E` |
| **Pause / Exit / Back** | Android Back button / `EXIT` button | `Esc` |

---

## Installing the APK (Android)

1. Download **`PocketFighter2D.apk`** from the [Releases page](https://github.com/samaed-samee/Pocket-Fighter-2D/releases/latest).
2. Open the downloaded APK on your Android device (Android 5.0+ / API 21+, `arm64-v8a` or `armeabi-v7a`).
3. Allow **"Install unknown apps"** if prompted, then install and launch **Pocket Fighter 2D**.

---

## Building from Source

### Prerequisites
- **Godot 4.3+** (Standard build, GL Compatibility renderer)
- **Godot 4.3 Android Export Templates**
- **Android SDK** (`build-tools/34.0.0`) & **JDK 17/21** (for APK export)

### Run Locally
```bash
git clone https://github.com/samaed-samee/Pocket-Fighter-2D.git
cd Pocket-Fighter-2D
godot4 --path .
```

### Export Debug Android APK
```bash
mkdir -p build
godot4 --headless --path . --export-debug "Android" build/PocketFighter2D.apk
```

---

## Project Structure

```text
Pocket-Fighter-2D/
├── project.godot          # Display (1280x720 landscape), input map & physics layers
├── export_presets.cfg     # Android export preset (v7.2.0, adaptive icons, ABIs)
├── arena.tscn / arena.gd  # Arenas, combat loop, HUD, menus, Victory/Defeat & Exit Dialog
├── fighter.tscn / fighter.gd  # Skeleton2D rig, physics, WWE combos, hair/sash & floor grounding
├── enemy_ai.gd            # Escalating AI state machine (chase, combo, block, jump, super)
├── game_data.gd           # Roster stats, 8 levels, 6 power-ups & persistent JSON save
├── fighter_textures.gd    # Preloaded rigs, portraits, hair crowns, stages & power icons
├── assets/
│   ├── fonts/             # RussoOne & ChakraPetch typography
│   ├── rig/p1..p9/        # 11-part articulated PNGs & clean hair_crown.png sprites
│   ├── sfx/               # 11 organic WAV SFX & arena BGM
│   ├── stages/            # 6 stage backgrounds
│   ├── ui/                # Portraits, metallic logos, slanted buttons, banners & power icons
│   └── vfx/               # Sparks, lightning arcs, shockwave rings, craters & dust puffs
└── docs/                  # README preview screenshots
```

---

## Topics

`godot` · `godot4` · `gdscript` · `fighting-game` · `2d-game` · `android-game` · `apk` · `anime-game` · `mobile-game` · `skeleton2d` · `game-development`

---

## Credits & Notes

- Built with [Godot Engine 4.3](https://godotengine.org/) (GDScript 2.0, static typing throughout).
- Fonts: `Russo One` and `Chakra Petch`.
- Package ID: `com.pocketfighter.game` | Version: `7.2.0` (`versionCode 9`).
