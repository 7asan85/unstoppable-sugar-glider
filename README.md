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

Player movement, jump, glide and dash controls and their input mappings have been removed as requested. The character remains in the scene as a passive actor with gravity and idle animation.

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


## Android touch controls
- Drag the virtual stick in the lower-left area to move relative to the camera.
- Drag in the upper/right play area to orbit the camera.
- Jump, Glide, and Dash remain separate buttons on the right and can be pressed while moving or looking.
- The left stick and right camera area use independent touch IDs for simultaneous multi-touch.
