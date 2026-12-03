# ZERO HOUR — Godot Prototype

This is the Godot migration workspace. It is kept on the `godot-prototype` branch so the earlier Unity files remain untouched.

## Engine
Godot 4.3 stable, using the Mobile/Compatibility renderer (OpenGL) for broad Android device support.

## Open and run
1. Install the free Godot 4.3 Standard editor (no Unity account or license needed).
2. Import this folder: `Godot/project.godot`.
3. Open the project and press F6/F5 to run the training-yard prototype.

## Current scope
- Procedural 3D training yard with cover blocks and target dummies.
- First-person camera and keyboard/mouse movement.
- Basic hitscan firing and target health.
- Local XP/level persistence with starter-to-legendary unlock tiers.
- Android update-manifest checker foundation.

## Not implemented yet
This is an initial migration scaffold, not a finished mobile game. Touch joystick/look drag, polished character models and animations, weapon models, online multiplayer, matchmaking, accounts/cloud saves, and production Android signing/build automation still need implementation and device testing. The update checker reports a newer manifest; it does not silently replace an installed APK.

## Android export
Install Godot export templates from the editor, then configure an Android export preset and Android SDK/JDK paths. A successful APK still needs to be built and tested on a real phone.
