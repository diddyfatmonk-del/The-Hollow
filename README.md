# THE HOLLOW

An original multiplayer-ready VR horror prototype for Meta Quest, built with Godot 4 and OpenXR.

## Current prototype scope
- OpenXR Android/Quest project scaffold.
- Gorilla Tag-inspired arm-swing locomotion prototype: push against nearby surfaces with tracked controllers to move.
- Procedural abandoned forest / facility atmosphere, fog and lighting.
- A simple roaming creature prototype.
- Android APK build workflow via GitHub Actions.

## Build
Push to the `main` branch or manually run **Build Quest APK** from the Actions tab. The workflow installs Godot and Android build tools and uploads the APK as a workflow artifact.

## Important
This is an early playable prototype, not a finished multiplayer release. Online multiplayer, polished hand tracking, audio, authored art, and gameplay balancing still need development. The APK is intended for sideloading on a compatible Meta Quest headset; Android/Quest OpenXR compatibility can vary by device and runtime.

## Controls
Use the two tracked controllers to push against nearby surfaces to propel yourself. The initial prototype uses controller tracking; hand tracking and online multiplayer are planned follow-up milestones.
