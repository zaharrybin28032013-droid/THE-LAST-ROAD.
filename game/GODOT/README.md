# THE LAST ROAD — Godot Android prototype

The Godot prototype is in `game/GODOT/`. The original Unity files remain in the repository unchanged.

## First playable build
- First-person camera.
- Touch controls: left side to move, right side to look around.
- Sprint button.
- A stylized steppe, long asphalt road, warning gate, abandoned car, gas station and house.
- Android export preset targets ARM64.

## Build APK
GitHub Actions workflow: **Build THE LAST ROAD Android APK**.
It runs on pushes to `godot/android-prototype` that change `game/GODOT/**`, or manually via workflow_dispatch.

Godot 4.4.1, its Android export templates, Java 17 and Android SDK are installed by the workflow. No Unity license or local PC is needed. The APK is uploaded as the workflow artifact **THE-LAST-ROAD-APK**.
