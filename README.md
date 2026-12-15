# Glider's Canopy — رحلة الشوجر جلايدر: أجنحة الغابة

A Godot 4 3D movement prototype for Android and desktop.

## Controls

**Android touch controls:** on-screen directional buttons, Jump, Glide and Dash.

**Keyboard:** WASD to move, Space to jump, hold F to glide, Shift to dash.

## Included
- Procedurally created 3D forest platforms, trees and trunk collision
- Basic character movement, jump, glide, dive and pull-up
- Glowing nectar pickups that recharge air dashes
- Hazard damage, respawn and live health/nectar HUD
- On-screen touch controls for mobile
- Android export preset and GitHub Actions APK workflow

This is still an early prototype, not the complete ten-stage game. Remaining milestones include a proper animated sugar-glider model, thermal updrafts, wall-climbing and wall-jumps, checkpoints, level progression, enemy plants, boss fight, sound and polish.

## Run
Open the project in Godot 4.3 and run `Main.tscn`.

## Android APK
The GitHub Actions workflow runs on pushes to `main` and can also be started manually from the Actions tab. When a run succeeds, download `GlidersCanopy-Android-APK` from its Artifacts section.
