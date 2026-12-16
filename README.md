# Glider's Canopy — رحلة الشوجر جلايدر: أجنحة الغابة

A Godot 4.3 3D aerial platform-adventure prototype for Android and desktop.

## Ten-stage campaign

1. **Dawn Canopy** — learn jumping and gliding; avoid sticky dew.
2. **Giant Pitcher Swamp** — use thermal updrafts above digestive pitcher plants.
3. **Strangling Vine Maze** — navigate a faster thorn-vine route.
4. **Crushing Trap Valley** — time movement around snapping flytrap hazards and crosswinds.
5. **Luminous Spore Jungle** — glowing hazards mark the dark route.
6. **Pollen Storm** — stronger shifting wind tests dive control.
7. **Rising Roots Peak** — climb a higher, denser platform route.
8. **Toxic Bloom Greenhouse** — denser hazards demand careful dash-charge use.
9. **Dark Heart of the Forest** — a longer gauntlet combining the earlier challenges.
10. **Throne of the Mother Tree** — dash through three glowing weak points, then reach the escape ring.

## Current prototype state

A new multi-touch mobile control system is active: the left virtual joystick moves the glider, while separate Jump, Glide and Dash buttons remain independently tracked. You can hold the joystick to run and press Jump at the same time; each finger is tracked separately so simultaneous actions do not cancel movement. Desktop keyboard fallback: WASD/arrows to move, Space to jump, F to glide and Shift to dash.

## Project contents

- Procedurally generated ten-stage 3D campaign and themed obstacle layouts
- Checkpoints, health and respawn feedback
- Final Mother Tree environment
- HUD
- Android export preset and GitHub Actions APK workflow

## Run locally

Open the project in Godot 4.3 and run `Main.tscn`.

## Android APK

Every push to `main` triggers **Godot Android Build**. You can also start it manually from the Actions tab. When a run succeeds, download `GlidersCanopy-Android-APK` from its Artifacts section.

This is an expanded playable prototype. Visual assets, animation, audio, level-specific bespoke geometry, balancing and physical-device testing remain polish tasks; the generated stages are not yet a finished commercial game.


## Mobile controls
- **Left virtual joystick:** run in any direction.
- **Jump:** tap while holding the joystick to jump without interrupting running input.
- **Glide:** hold while airborne to slow the fall; thermal columns add lift.
- **Dash:** tap to burst in the current movement direction (three charges per stage).
- Each touch has its own finger ID, so joystick movement and action buttons can be used together.
