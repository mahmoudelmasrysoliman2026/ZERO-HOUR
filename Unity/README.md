# ZERO HOUR — Unity Android Prototype

This folder is a Unity project root (not just a scripts folder). It contains the runtime-generated 3D training prototype, package manifest, project version, editor APK build entry point, and Android build workflow.

## Open locally
1. Install Unity Hub.
2. Install **Unity 2022.3.62f1** with **Android Build Support**, including Android SDK & NDK Tools and OpenJDK.
3. In Unity Hub choose **Add > Add project from disk** and select this repository's `Unity` folder.
4. Let Unity import packages. In **Edit > Project Settings > Player > Other Settings**, set **Active Input Handling** to **Both** (or Input Manager Old), then restart if prompted.
5. Open or create an empty scene and press Play. The prototype bootstrap creates a basic 3D training arena automatically.
6. To build locally, use **ZERO HOUR > Build Android APK** from the Unity menu. The APK is written to `Unity/Builds/Android/ZERO-HOUR.apk`.

## Build from GitHub Actions
The repository includes `.github/workflows/android-apk.yml`. It is started manually from **GitHub > Actions > ZERO HOUR Android APK > Run workflow**.

Before the first run, add a repository Actions secret named `UNITY_LICENSE` containing a valid Unity Personal/Plus/Pro license activation file. The workflow then builds an APK and uploads it as an artifact named `ZERO-HOUR-Android-APK`. Download the artifact from the completed workflow run. A failed or unlicensed run does not produce an APK.

## Included prototype systems
- Runtime-created 3D training yard with cover and target dummies.
- Basic movement, look, jump, firing, ammo and reload controls.
- Touch HUD plus keyboard/mouse fallback.
- Local XP/level progression stored with PlayerPrefs.
- Progression tiers: starter (level 1), uncommon (3), rare (7), epic (12), legendary (20).
- Male/female selection data model (the actual character selection UI and 3D models are not yet implemented).
- Update manifest checker. The update action opens a store/release page; it does not silently replace the installed APK.

## Important limitations
This is an early single-player prototype using placeholder primitives. It is not a finished commercial-quality shooter. There are no realistic character/weapon assets, online multiplayer, matchmaking, accounts, cloud saves, anti-cheat, Battle Royale circle, or 5v5 servers yet. The update manifest is a foundation, not a complete live-content delivery system.

The GitHub repository does not contain a prebuilt APK until a successful Android build workflow has completed.
