# Barista Life

Barista Life is a Godot 4.4 first-person cafe simulator prototype. Phase 1 is playable on desktop and Android: explore a cozy, procedural cafe, look around, and interact with the espresso machine, grinder, register, cups, supply shelf, table, and bin.

## Project layout

```text
.
├── .github/workflows/android-apk.yml
├── export_presets.cfg
├── project.godot
├── scenes/
│   ├── cafe/cafe.tscn
│   ├── main/main.tscn
│   └── player/player.tscn
└── scripts/
    ├── cafe/cafe_environment.gd
    ├── interaction/interactable.gd
    ├── main/main.gd
    ├── player/player_controller.gd
    └── ui/mobile_controls.gd
```

## Scene hierarchies

**Main** (`scenes/main/main.tscn`)

```text
Main (Node3D, main.gd)
├── Cafe (cafe.tscn)
├── Player (player.tscn)
└── HUD (CanvasLayer)
    ├── HudRoot (Control; runtime HUD labels)
    └── MobileControls (Control, mobile_controls.gd)
```

**Player** (`scenes/player/player.tscn`)

```text
Player (CharacterBody3D, player_controller.gd)
├── CollisionShape3D (capsule)
└── Head (Node3D)
    └── Camera3D
        └── InteractionRay (RayCast3D; detects interactable Areas)
```

**Cafe** (`scenes/cafe/cafe.tscn`)

```text
Cafe (Node3D, cafe_environment.gd)
└── Procedurally generated room, lights, furniture, props, and interactable Areas
```

The cafe script builds the meshes and collision shapes at runtime, so no external assets are needed. `Interactable` is the reusable Area3D base; each cafe station provides its own prompt and response.

## Input and controls

The input map is in `project.godot`: WASD / arrow keys to move, mouse to look, Space to jump, Shift to sprint, E to interact, and Esc to release or recapture the mouse. On Android, drag the right side of the screen to look; use the lower-left virtual stick to move and the lower-right **JUMP** and **USE** buttons. Android uses the same scene and gameplay scripts.

## Run and export

Open the repository folder in Godot 4.4.1 and run `scenes/main/main.tscn` (also configured as the project main scene). To export locally, install the matching Android export templates and Android SDK, then choose the **Android** preset. The preset targets arm64 and creates an unsigned-for-store debug APK.

GitHub Actions runs on pushes to `main`, pull requests, or manual dispatch. The **Build Android APK** workflow exports `build/BaristaLife.apk` and uploads it as the `barista-life-android` artifact.

## Phase 1 test checklist

- [ ] Run `godot --headless --path . --script res://tests/phase1_smoke.gd` to verify raycast interaction.
- [ ] Project opens and launches into the cafe.
- [ ] WASD and arrow keys move the player without walking through walls, furniture, or the counter.
- [ ] Mouse look rotates the camera; vertical rotation is clamped.
- [ ] Space jumps, Shift sprints, and Esc releases/recaptures the mouse.
- [ ] Looking at a station shows its contextual prompt; looking away clears it.
- [ ] E produces the correct response for the espresso machine, grinder, register, cup shelf, supply shelf, table, and bin.
- [ ] On an Android device, the virtual stick moves, right-side drag looks, and JUMP / USE work.
- [ ] The Android workflow produces and uploads `BaristaLife.apk`.