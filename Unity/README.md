# ZERO HOUR — Unity Mobile Prototype

This repository now includes a runtime-generated **3D training-yard prototype foundation** for Android/iOS development.

## Open it in Unity
1. Install Unity Hub and a supported Unity 2022.3 LTS editor.
2. Create a new **3D (Built-In Render Pipeline)** project named ZERO-HOUR. The current prototype uses Unity's built-in primitives and UI Text.
3. Copy this repository's `Unity/Assets` folder into the new project's root `Assets` folder.
4. In **Project Settings → Player → Active Input Handling**, choose **Both** or **Input Manager (Old)**.
5. Open any empty scene and press Play. `ZeroHourMobileBootstrap` creates a simple 3D training arena, player controller, targets and touch HUD automatically.
6. For Android, install Android Build Support (SDK, NDK and OpenJDK) in Unity Hub, switch Build Settings to Android, then build an APK for local testing.

## Included prototype systems
- Runtime-created 3D practice arena with cover and target dummies.
- Basic movement, look, jump, firing, ammo and reload controls.
- Touch-screen movement/look and on-screen fire/jump/reload controls, plus keyboard/mouse fallback.
- Local XP/level progression stored with PlayerPrefs.
- Progression tiers: starter (level 1), uncommon (3), rare (7), epic (12), legendary (20).
- Male/female selection data model is prepared in `PlayerProgression`; a polished character-selection screen and distinct 3D character models are not yet implemented.
- Update manifest checker and an in-game **Update now** action. It checks `Unity/updates/android.json` after that JSON is hosted at the configured URL.

## Update system setup
Publish the JSON manifest at the configured URL in `UpdateChecker.cs`. Increase `version`, update `notes`, and set `storeUrl` to the official Google Play listing or a trusted release page. The button opens that destination; Android app-package updates must be installed through the store or Android's package installer. This is not a silent self-updater and does not yet download Addressables/AssetBundles for live content updates.

## Current limitations — read before testing
- This is an early local single-player prototype, not a finished commercial game.
- The current player and environment use placeholder primitives, not final realistic male/female models, gold outfits, weapon models, animation or production art.
- No online multiplayer, matchmaking, accounts, cloud saves, anti-cheat, battle royale circle, or 5v5 server is implemented.
- Progress is local to the device and is not secure against editing; production progression must be validated by a backend.
- The Unity project must be created and built with Unity. The GitHub repository does not itself contain a compiled APK or an iOS app.

## Next milestone
Add real character/weapon assets, a selection and inventory UI, production mobile input, persistent update delivery (Addressables), and then a server-authoritative multiplayer test.
