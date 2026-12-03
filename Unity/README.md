# ZERO HOUR — Unity Prototype 0.1

This folder contains the first playable foundation scripts for the ZERO HOUR mobile shooter prototype.

## Unity setup
- Recommended editor: Unity 2022.3 LTS or a newer supported LTS release.
- Create a 3D (URP) project, then copy the `Assets` folder from this directory into the project.
- Create a Player object and add a `CharacterController` and `PlayerMovement`.
- Assign a camera to `PlayerMovement.cameraTransform`.
- Create first-person and third-person camera objects and assign them to `CameraModeSwitcher`.
- Add `WeaponController` to the weapon/player object and assign the aiming camera.
- Add `Health` to test targets.

## Prototype desktop controls
- WASD: move
- Left Shift: sprint
- Space: jump
- V: switch first/third person
- Left mouse: fire
- R: reload

## Important scope
These are local single-player prototype scripts using Unity's legacy Input Manager. They are not yet a production mobile control scheme, authoritative multiplayer combat, matchmaking, anti-cheat, or a complete game. Mobile UI and network authority will be added in later milestones.

## Next milestone
Build a test arena, add mobile touch controls and weapon feedback, then introduce a server-authoritative multiplayer architecture.
