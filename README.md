# MashRoom — Mushroom Horror

A cozy-but-tense 2D stealth game made with **Godot 4.8**.

You are a tiny fly agaric mushroom living in a twilight forest. Mushroom pickers roam the
glade, collect wild mushrooms into their baskets, and will happily pluck you too if they
catch you in the open. Rescue the trapped mushrooms from the pickers' baskets, use the
forest bushes and a puffball-style spore smoke ability to survive, and save the minimum
required number of mushrooms before sunset.

**Author:** Dmitry Osin <d@osin.pro>
**GitHub:** [github.com/dmitry-osin](https://github.com/dmitry-osin)

---

## Screenshots

| Main menu | Settings |
|---|---|
| ![MashRoom main menu](docs/screenshots/main-menu.png) | ![Settings screen](docs/screenshots/settings.png) |

| Gameplay — pickers collecting wild mushrooms | Hiding in a bush while pickers take tea breaks |
|---|---|
| ![Gameplay](docs/screenshots/gameplay.png) | ![Hiding in a bush](docs/screenshots/hiding-in-bush.png) |

| Spore smoke ability stunning a picker | Android touch controls (1600×720 wide layout) |
|---|---|
| ![Spore smoke ability](docs/screenshots/spore-smoke.png) | ![Android touch controls](docs/screenshots/android-touch-controls.png) |

---

## Table of Contents

- [Screenshots](#screenshots)
- [Gameplay Overview](#gameplay-overview)
- [Characters](#characters)
- [Controls](#controls)
- [Game Rules and Mechanics](#game-rules-and-mechanics)
- [Settings](#settings)
- [Visual and Audio Assets](#visual-and-audio-assets)
- [Project Structure](#project-structure)
- [Technical Notes](#technical-notes)
- [Tools and Asset Generation](#tools-and-asset-generation)
- [Running and Exporting](#running-and-exporting)
- [Android Build Setup](#android-build-setup)
- [Development History](#development-history)
- [Credits](#credits)

---

## Gameplay Overview

- **Genre:** top-down 2D stealth / arcade / rescue game
- **View:** fixed-camera forest clearing, 1280×720 design resolution
- **Session length:** 3 minutes by default (configurable)
- **Platforms:** desktop (keyboard) and Android (touch controls)
- **Engine:** Godot 4.8 (GDScript, Forward+ renderer)

The player controls a small red fly agaric mushroom. Three pickers patrol the forest,
spot wild mushrooms, run to collect them, deposit them into their assigned baskets, and
chase the player. The player can hide in bushes, sneak around trees, free mushrooms from
baskets, and release a spore smoke cloud to stun a picker.

### Win and Lose Conditions

- **Victory:** rescue the required number of mushrooms before the round timer expires.
  The required amount is calculated from the minimum rescue percentage setting:
  `ceil(total_mushrooms * min_rescue_percent / 100)`.
  By default this is **12 of 12 (100%)**.
- **Defeat (caught):** a picker gets close enough to grab the player. On open ground this
  happens very quickly; inside a bush it takes noticeably longer.
- **Defeat (timeout):** the round timer reaches zero before the rescue goal is reached.

### Round Flow

1. Title menu is shown with **Play**, **Sound**, **Settings**, and control hints.
2. Starting a round spawns wild mushrooms at random positions near the pickers' patrol
   routes. All baskets start empty.
3. Pickers patrol, collect wild mushrooms, take occasional tea/alcohol breaks, and hunt
   the player.
4. The player frees mushrooms from baskets, one mushroom per interaction, with a cooldown
   between rescues.
5. Reaching the required rescue count triggers the victory screen; being caught or running
   out of time triggers a defeat screen with round statistics.

---

## Characters

### Player — The Fly Agaric

A small, cute red mushroom with white spots. The player can move, hide in bushes, hold a
rescue interaction near a non-empty basket, and release a spore smoke cloud.

### Pickers (NPCs)

Each picker has their own sprite, name, patrol route, and basket. Every basket is
permanently assigned to one picker.

| Name | Sprite | Notes |
|---|---|---|
| **Машик** (Mashik) | `picker_mashik.svg` | Woman in a green kerchief and plum-colored coat |
| **Папушка** (Papushka) | `picker_papushka.svg` | Bearded man in a cap and blue coat |
| **Друг Папушки** (Drug Papushki) | `picker_drug_papushki.svg` | Young picker in a green cap and red-brown coat |

Each picker:

- follows a looping patrol route with short looks around at waypoints;
- has a vision cone that is blocked by trees;
- becomes suspicious when seeing the player, then chases;
- calls nearby teammates for help when starting a chase;
- searches the nearest bushes after losing sight of the player;
- investigates rustles in bushes and can be distracted by wild mushrooms;
- takes **1–2 five-second breaks per round** and alternates between a cup of tea
  (`tea_cup.svg`) and a shot glass (`shot_glass.svg`) above their head;
- fades slightly while walking beneath a tree canopy;
- can be stunned by spore smoke.

### Wild Mushrooms

Small orange-brown mushrooms are scattered around the glade at the start of the round.
They do not respawn. When a picker sees one, the picker speeds up and collects it. The
mushroom disappears from the map and is added to that picker's own basket as an icon plus
a count above the basket.

---

## Controls

### Desktop (Keyboard)

| Action | Key |
|---|---|
| Move | `WASD` or arrow keys |
| Rescue a mushroom from a basket | Hold `E` near a non-empty basket |
| Release spore smoke | `Space` or `Q` |
| Pause / resume | `P` or `Esc` |
| Restart round | `R` |
| Toggle sound | `M` |
| Menu navigation | Mouse, `Enter`, `Space` on focused buttons |

### Android (Touch)

Touch controls automatically appear on mobile/touchscreen devices:

- **Large virtual joystick** at the bottom-left: movement, with the knob constrained inside
  the base circle.
- **«СПАСТИ» (Rescue) button** at the bottom-right: press and hold near a non-empty basket.
  Holding this button anchors the mushroom so it stands still and can complete the rescue,
  even if the joystick finger is still on the joystick.
- **«ДЫМ» (Smoke) button**: releases spore smoke and shows the cooldown ring/countdown.
- **Pause button**: top-right below the HUD bar.
- All menus, settings buttons, and `−`/`+` controls are touch-friendly.

Touch input is handled through real multi-touch events (`InputEventScreenTouch` /
`InputEventScreenDrag`). Emulated mouse events from touch are ignored on touch devices to
avoid stuck joystick states.

---

## Game Rules and Mechanics

### Visibility, Bushes, and Trees

- Bushes are hiding spots. Inside a bush the player becomes semi-transparent and leaves
  cover the sprite.
- Detection in a bush uses a much shorter range (55 px) and a slower suspicion rate. A
  picker must be very close for a while to notice the player.
- Outside bushes, the player is visible in the normal vision cone and is detected quickly.
- Moving inside a bush produces rustling noise that can attract nearby pickers.
  Standing still in a bush is silent.
- Trees are solid obstacles and block line of sight.
- Picker sprites fade slightly under tree canopies, giving the feeling that they are
  passing beneath the foliage.

### Catching the Player

- If the player is **not in a bush**, a picker within 30 px grabs the player in about
  **0.15 seconds**.
- If the player is **in a bush**, the picker needs **1.8 seconds** of continuous close
  proximity to pull the player out. The grab progress resets if the player gets out of
  range.
- While being grabbed, the HUD shows a warning: `СРЫВАЮТ!` / `ТЕБЯ СРЫВАЮТ! УБЕГАЙ!`.

### Baskets and Rescues

- There are three baskets on the map, one per picker, fixed to positions near that
  picker's patrol area:
  - Машик: `(300, 540)`
  - Папушка: `(1080, 335)`
  - Друг Папушки: `(420, 235)`
- Every basket starts empty and is labelled with its owner's name.
- Pickers deposit collected wild mushrooms into their own basket. The basket shows a
  mushroom icon and its current count above the basket. At zero mushrooms the icon and
  count are hidden and the basket sprite becomes empty.
- The player holds `E` (or «СПАСТИ» on touch) near a non-empty basket to free **one**
  mushroom at a time. Base rescue time is **1.7 seconds**.
- Rescued mushrooms leave the game immediately; nothing is spawned back onto the map.
- After a successful rescue there is a cooldown before the next rescue (default
  **7 seconds**).
- HUD shows the rescue goal as `СПАСЕНО: rescued / goal`.

### Spore Smoke Ability

- Activated with `Space` / `Q` or the «ДЫМ» button.
- Cooldown: **20 seconds** by default.
- A puffball-like spore cloud is released at the player's position, with radius **75 px**
  (comparable to a bush).
- The cloud **lingers in the air for 3 seconds**. Any picker that is inside the cloud or
  runs through it during those 3 seconds is stunned once per cloud; multiple pickers can
  be stunned by the same cloud.
- Stun duration: **7 seconds** by default.
- A stunned picker stops moving, loses suspicion and tracking, cannot see or hear the
  player, and cannot collect mushrooms. Stars appear over the stunned picker's head.
- After the stun ends, the picker returns to patrol.
- The HUD ability indicator shows `ГОТОВ` or the remaining cooldown with a progress bar.

### Tea and Alcohol Breaks

- Each picker takes 1–2 breaks per round. A break lasts 5 seconds and the picker stands
  still.
- The icon above the picker's head alternates between a tea cup and a shot glass.
- Breaks are interrupted if the picker notices the player, hears noise, or is called by
  a teammate.
- Pickers do not collect wild mushrooms or patrol during a break.

### Wild Mushroom Collection

- Wild mushrooms are placed randomly near patrol routes (avoiding trees, bushes,
  baskets, the player spawn, and pickers at spawn).
- Pickers spot wild mushrooms within a 235 px cone, with line-of-sight checks against
  trees.
- The picker enters a `COLLECT` state, runs faster, and picks up the mushroom at close
  range.
- Pickups play `pickup.wav` and add the mushroom to that picker's assigned basket.

---

## Settings

The main menu contains a **Settings** section (`НАСТРОЙКИ`) with `−` / `+` controls.
Values persist in `user://gameplay_settings.cfg` and apply to the next round.

| Setting | Default | Range / step | Description |
|---|---:|---|---|
| Spore smoke cooldown | 20 s | 5–60 s, step 5 | Time before the ability can be used again |
| Next rescue wait | 7 s | 1–20 s, step 1 | Cooldown between freeing mushrooms |
| Spore stun duration | 7 s | 1–15 s, step 1 | How long a picker stays stunned |
| Round duration | 3:00 (180 s) | 30–600 s, step 15 | Time until sunset |
| Mushroom count | 12 | 1–24, step 1 | Total wild mushrooms spawned per round |
| Minimum rescue percent | 100% | 5–100%, step 5 | Percentage of mushrooms required to win |

A **Reset to defaults** button restores all values above.

Sound on/off is stored separately in `user://settings.cfg`. Audio is enabled by default.

---

## Visual and Audio Assets

All game visuals are original procedural vector assets generated by the repository's own
tools, plus rendered PNGs for launcher/splash usage.

### Sprites (`assets/sprites/`)

| File | Purpose |
|---|---|
| `forest_ground.svg` | Full-screen forest floor with path, grass, flowers, leaves |
| `tree_pine.svg`, `tree_autumn.svg`, `tree_blue.svg` | Three tree canopy variants |
| `bush.svg` | Hiding bush with dark hollow center |
| `mushroom.svg` | Player fly agaric sprite |
| `leaves_cover.svg` | Leaf overlay while hiding in a bush |
| `wild_mushroom.svg` | Collectible wild mushroom |
| `friend_basket.svg`, `basket_empty.svg` | Non-empty and empty basket sprites |
| `friend.svg` | Small mushroom friend icon |
| `picker_mashik.svg`, `picker_papushka.svg`, `picker_drug_papushki.svg` | Picker characters |
| `firefly.svg` | Ambient glowing firefly |
| `tea_cup.svg`, `shot_glass.svg` | Picker break icons |
| `stun_stars.svg` | Stun indicator above a picker's head |
| `spore_smoke.svg` | Spore smoke cloud texture |

### UI and Branding (`assets/ui/`)

| File | Purpose |
|---|---|
| `menu_bg.svg` | Main menu background, 1280×720 (16:9) |
| `menu_bg_wide.svg` | Wide main menu background, 1600×720 (20:9 / ultra-wide) |
| `splash.svg`, `splash.png` | Boot splash illustration, 1280×720 |
| `icon_adaptive_bg.svg`, `icon_adaptive_bg_432.png` | Android adaptive icon background |
| `icon_adaptive_fg.svg`, `icon_adaptive_fg_432.png` | Android adaptive icon foreground |
| `icon_main_192.png` | Android legacy launcher icon (192×192) |
| `icon.svg` (project root) | Application icon source (512×512) |

### Audio (`assets/audio/`)

All sound effects and ambience are synthesized by `tools/make_audio.py`.

| File | Purpose |
|---|---|
| `ambience.wav` | Looping forest ambience (wind, soft pads, distant birds) |
| `click.wav` | UI click |
| `start.wav` | Round start chime |
| `hide.wav` | Entering a bush |
| `rustle.wav` | Moving inside a bush |
| `suspect.wav` | Picker becomes suspicious |
| `alert.wav` | Picker starts chasing / calls for help |
| `pickup.wav` | Picker collects a wild mushroom |
| `rescue.wav` | Mushroom successfully rescued |
| `spore.wav` | Spore smoke released |
| `caught.wav` | Player caught |
| `win.wav` | Victory |
| `fail.wav` | Sunset timeout failure |

---

## Project Structure

```text
mashroom/
├─ project.godot                 # Godot project configuration
├─ export_presets.cfg            # Android export preset and launcher/splash settings
├─ icon.svg                      # Application icon source
├─ scenes/
│  └─ main.tscn                  # Main scene: Forest, Entities, Audio, TouchControls, HUD, Menu
├─ scripts/
│  ├─ game.gd                    # Game controller, state machine, settings, scoring, abilities
│  ├─ mushroom.gd                # Player movement, animation, bush hiding, noise emission
│  ├─ gatherer.gd                # NPC AI: patrol, vision, chase, search, collect, tea, stun
│  ├─ basket.gd                  # Per-picker basket: mushroom count, icon, rescue progress
│  ├─ wild_mushroom.gd           # Collectible wild mushroom entity
│  ├─ forest.gd                  # Forest rendering, trees/bushes queries, fireflies, layout scaling
│  ├─ smoke_cloud.gd             # 3-second lingering spore cloud
│  ├─ touch_controls.gd          # Android virtual joystick, action buttons, multi-touch handling
│  ├─ hud.gd                     # Responsive in-game heads-up display
│  ├─ menu.gd                    # Title, pause, settings, win/lose overlays
│  ├─ audio.gd                   # Ambience and SFX manager, persistent sound toggle
│  └─ shapes.gd                  # Shared ellipse drawing helper
├─ assets/
│  ├─ sprites/                   # Gameplay SVG sprites and import metadata
│  ├─ audio/                     # Synthesized WAV sound effects and ambience
│  └─ ui/                        # Menu backgrounds, splash, launcher icon PNG/SVG files
├─ docs/
│  └─ screenshots/               # In-game screenshots embedded in this README
├─ tools/
│  ├─ make_sprites.py            # Generates all SVG sprites, backgrounds, icon layers
│  ├─ make_audio.py              # Generates all WAV effects and ambience
│  └─ render_pngs.gd             # Rasterizes SVG icon/splash sources to PNG via Godot
├─ addons/
│  └─ godot_mcp_toolkit/         # Godot MCP Toolkit editor plugin (third-party, MIT)
├─ .mcp.json                     # MCP configuration for compatible clients
├─ opencode.json                 # OpenCode MCP server configuration
├─ .gitignore
├─ .editorconfig
└─ .gitattributes
```

---

## Technical Notes

- **Engine:** Godot 4.8 stable, GDScript.
- **Main scene:** `res://scenes/main.tscn`.
- **Internal resolution:** 1280×720.
- **Stretch:** `canvas_items`, aspect `expand`. On wide phones (e.g. Honor Magic 8 Pro)
  the logical viewport expands horizontally; the HUD stretches to the full width, the
  forest background is scaled to the full viewport, and the playable world is centered.
- **Menu backgrounds:** `menu_bg.svg` for normal aspect and `menu_bg_wide.svg` for
  aspect ratio ≥ 1.95.
- **Touch UI detection:** automatically enabled when
  `OS.has_feature("mobile")` or `DisplayServer.is_touchscreen_available()` is true.
  It can also be toggled in runtime for testing via `game.set_touch_ui_active(bool)`.
- **Multi-touch:** joystick and rescue button are tracked independently by touch index.
- **Audio bus:** master bus mute state is controlled by the sound toggle.
- **Gameplay settings:** stored in `user://gameplay_settings.cfg`.
- **Audio setting:** stored in `user://settings.cfg`.
- **Android export preset:** `MashRoom` in `export_presets.cfg`, arm64-v8a, signed release
  output `mashroom.apk` (APK and `.idsig` are ignored by git).
- **Launcher icons:** `export_presets.cfg` points to `assets/ui/icon_main_192.png`,
  `assets/ui/icon_adaptive_fg_432.png`, and `assets/ui/icon_adaptive_bg_432.png`.
- **Boot splash:** `application/boot_splash/image = res://assets/ui/splash.png`, dark
  green background, minimum display time 1000 ms.
- **Project settings:** `application/config/name = "MashRoom - Грибной хоррор"`.

### Godot MCP Integration

The repository includes the Godot MCP Toolkit addon and generated MCP configs. The
plugin itself is third-party software under `addons/godot_mcp_toolkit/` (MIT license).
`.mcp.json` and `opencode.json` configure the `godot-mcp-toolkit` bridge for local
development and playtesting.

---

## Tools and Asset Generation

### Regenerate sprites and backgrounds

```bash
python tools/make_sprites.py
```

Writes all gameplay SVG sprites, `forest_ground.svg`, `menu_bg.svg`,
`menu_bg_wide.svg`, icon layer SVGs, and `splash.svg`.

### Regenerate audio

```bash
python tools/make_audio.py
```

Synthesizes all WAV files in `assets/audio/`.

### Render PNG assets from SVG sources

```bash
godot --headless --path . --script res://tools/render_pngs.gd
```

Produces:

- `assets/ui/icon_main_192.png`
- `assets/ui/icon_adaptive_fg_432.png`
- `assets/ui/icon_adaptive_bg_432.png`
- `assets/ui/splash.png`

---

## Running and Exporting

### Run in editor

Open the project in Godot 4.8 and press **F5**, or run:

```bash
godot --path .
```

### Export for Android

1. Install Android SDK, JDK, and Godot export templates.
2. Configure the Android SDK/JDK paths in Godot Editor Settings.
3. Set up a debug or release keystore in the export preset.
4. Use **Project → Export → Android → Export Project**, or the Godot CLI export command.
5. Install the resulting APK on the device.

The existing `mashroom.apk` is a build artifact and is ignored by Git; re-export the APK
after changing code, icons, splash, or controls.

---

## Android Build Setup

Configured Android options include:

- **Package:** `MashRoom`
- **Architecture:** `arm64-v8a`
- **Rendering:** project Forward+ configuration, Windows D3D12 driver setting only affects
  Windows local runs
- **Orientation:** landscape (default project handheld orientation)
- **Immersive mode:** enabled
- **Launcher icons:** custom main icon and adaptive foreground/background
- **Boot splash:** custom Splash image from project settings
- **Touch UI:** virtual joystick, «СПАСТИ», «ДЫМ», pause button

---

## Development History

The project was built iteratively as a playable prototype:

1. **Base structure** — created the Godot project, enabled the Godot MCP Toolkit,
   wrote initial procedural 2D forest scene and game loop.
2. **Art and audio pass** — replaced procedural drawing with SVG sprites, added fireflies,
   synthesized sound effects and forest ambience, added title/pause/end menus.
3. **Smarter pickers** — added patrol lookarounds, suspicion states, chase/help calls,
   bush search after losing sight, and noise investigation.
4. **Mushroom rescue mechanic** — added baskets, held rescue interaction, rescue cooldown,
   and win/lose screens.
5. **Wild mushrooms and baskets** — random wild mushroom spawns, pickers collecting them,
   depositing them into assigned baskets, counts/icons on baskets, rescue cooldown, and
   round-win condition updates.
6. **NPC renaming and costumes** — Машик (woman in a green kerchief), Папушка, Друг Папушки,
   and updated asset names.
7. **Menu settings UI** — configurable ability cooldown, rescue cooldown, stun duration,
   round length, mushroom count, and minimum rescue percentage with persistence.
8. **Tea and alcohol breaks** — pickers take 1–2 five-second breaks per round and alternate
   tea cup and shot glass icons.
9. **Spore smoke ability** — puffball smoke cloud, lingering 3-second hazard radius,
   stun on entry, star indicator over stunned pickers, 20-second default cooldown.
10. **Android support** — adaptive full-width layout, large responsive touch controls,
    multi-touch joystick fixes, stopping movement while holding «СПАСТИ», app icon and
    boot splash assets, and widescreen menu background.
11. **Widescreen and touch fixes** — dedicated 20:9 menu background, full-viewport
    background scaling, adaptive HUD, larger joystick moved away from the screen edge,
    knob constrained inside the base ring, and rescue anchoring movement.

---

## Credits

- **Design, code, art, and audio:** Dmitry Osin <d@osin.pro>
- **GitHub:** [github.com/dmitry-osin](https://github.com/dmitry-osin)
- **Godot Engine:** [godotengine.org](https://godotengine.org)
- **Godot MCP Toolkit:** third-party addon included under `addons/godot_mcp_toolkit/`
  (MIT license; see `addons/godot_mcp_toolkit/LICENSE` and `ATTRIBUTIONS.md`).
