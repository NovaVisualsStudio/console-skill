# Nova Ancient Warrior - Android Compatibility and Performance Matrix

Status: engineering target and acceptance specification. This document does not claim that every device or Android release has passed physical testing.

Engine baseline: Godot 4.7.2
Android renderer baseline: Compatibility (OpenGL ES 3.0)
Desktop renderer: Forward+
Primary product target: High visual quality with scalable fallback tiers
Android startup quality: Balanced
Graphics preference: in-game Low / Balanced / High selector, persisted in save schema v3

## 1. Compatibility policy

Do not define compatibility by one handset. Validate across Android API generations, CPU ABIs, GPU vendors, memory classes, screen sizes, and OEM implementations.

Godot 4.7 documents Android 7.0 as the minimum OS for Compatibility and Android 9.0 for Mobile/Forward+ renderers. These are engine platform floors, not proof that this full 3D game will perform acceptably on every device at those floors.

Proposed broad support floor:
- Android 7.0 / API 24 or newer, subject to export-manifest verification and real-device validation.
- OpenGL ES 3.0-capable GPU for the Compatibility renderer.
- ARM64 as the primary production ABI; ARMv7 retained for compatible legacy devices while its performance and memory budgets remain viable.
- x86 and x86_64 are not included in the current Android export preset.

Do not claim universal support for every Android version, chipset, GPU driver, or device. Publish a tested compatibility list and known exclusions after validation.

## 2. Android validation matrix

Test representative versions in these buckets:
- Android 7 and 8: install, boot, renderer initialization, input, save/load, audio, and graceful exit.
- Android 9 and 10: Compatibility baseline plus lifecycle and graphics-driver regression.
- Android 11 and 12: permissions, storage behavior, background/foreground transitions, and save durability.
- Android 13 and 14: media permission behavior, edge-to-edge layout, and lifecycle.
- Android 15 and 16: current platform behavior, large-screen compatibility, input and graphics regressions.
- Latest stable Android available at release: target-SDK behavior and OEM regression.

For each bucket, include at least one representative device from each available GPU family in the test pool: Adreno, Mali, and PowerVR. Add both ARM64 and ARMv7 coverage where the ABI is supported. Include low, middle, and high memory classes and at least one tablet/foldable aspect ratio.

## 3. Graphics quality profiles currently implemented

The mobile render profile now exposes three tiers:
- High: 1.00 3D render scale, glow enabled, directional shadows enabled, 60 m shadow distance.
- Balanced: 0.88 3D render scale, glow and directional shadows enabled, 42 m shadow distance.
- Low: 0.70 3D render scale, glow and directional shadows disabled, 28 m shadow distance.

The 2D interface remains at the output viewport resolution while the 3D render buffer is scaled. Android starts on Balanced. Players can select Low, Balanced, or High in the in-game Quality panel, and the selection is stored in save schema v3. Desktop remains on High. These are initial tuning values, not benchmark-derived device thresholds.

Important remaining work:
- Add measured adaptive quality with hysteresis; do not change quality on one slow frame.
- Detect GPU-bound versus CPU-bound workloads before changing render scale. Resolution scaling helps GPU-bound scenes but does not fix CPU-bound AI, physics, or script costs.
- Add per-tier texture, shadow atlas, particle, animation, and level-of-detail budgets.
- Manual user override and save persistence are implemented. An automatic fallback controller does not exist yet.

## 4. Performance and stability acceptance

Measure each repeatable scene with the same camera path, enemy count, effects, orientation, brightness, and power mode.

Record:
- average FPS, 1% low FPS, frame-time percentiles and long spikes;
- peak and steady-state process memory;
- CPU and GPU frame time where available;
- thermal state and frame-rate degradation over a 20-minute sustained session;
- loading times, storage use, touch latency, missed inputs, and camera jitter;
- crashes, ANRs, audio dropouts, save corruption, and lifecycle failures.

Provisional goals:
- High: target stable 60 FPS on capable modern hardware.
- Balanced: prioritize consistent frame pacing, generally 45 to 60 FPS where the device supports it.
- Low: prioritize stable 30 FPS and input reliability on entry-level hardware.

These are targets, not current measured results. Do not claim a tier passed until the full gameplay scene is measured on representative hardware. Never lower the quality tier solely because a single frame is slow. Use rolling frame-time windows, hysteresis, and a cooldown to prevent quality oscillation.

Use Godot's profiler for engine-level CPU/GPU/script analysis and Android Perfetto traces for system-level scheduling, GPU, memory, and thermal investigation on supported Android releases. Record device model, OS build, GPU driver, game commit, APK hash, test duration, and benchmark scene with every result.

## 5. Release and store compliance

The current workflows produce a debug APK for QA and a CI-only AAB validation artifact. The APK workflow checks the application ID, minSdk 24, targetSdk 36, and APK v2/v3 signatures. The AAB workflow uses checksum-pinned Google Bundletool to validate bundle structure, inspect the actual base manifest, check minSdk/targetSdk/package/version, and confirm expected ARM ABIs. The AAB uses a disposable CI key and is not a store-ready release.

For Google Play, the production pipeline must:
- use a Gradle Android export and generate an Android App Bundle (AAB);
- target Android 16 / API 36 or higher under the policy effective August 31, 2026;
- keep the minimum API level separate from the target API level so older supported Android releases can still install;
- include ARM64; retain ARMv7 only if the final support and performance matrix justifies it;
- use a protected release keystore and Play App Signing; never commit keystore files or passwords;
- verify the final AAB, manifest min/target SDK, signing configuration, package identity, version code, native ABIs, and upload validation.

Do not set the final target SDK by guesswork. Pin the SDK, build-tools, NDK, and Gradle versions after a clean Godot 4.7.2 release-build validation. Recheck Google Play policy before each release.

## 6. Test gates

1. Static checks and GDScript parse/import.
2. Deterministic gameplay, combat, save, campaign, audio, and animation smoke tests.
3. Clean Android export and APK/AAB manifest inspection.
4. Emulator matrix for API-level installation, boot, lifecycle, and input regressions.
5. Physical-device matrix across GPU vendors and performance classes.
6. Sustained 20-minute gameplay benchmark and thermal/frame-pacing review.
7. Signed release artifact, package verification, and final regression on the exact release commit.

A green hosted workflow is necessary but not sufficient. Emulator tests cannot replace real GPU-driver, touch, thermal, and OEM validation.

## 7. Engineering principles

- Keep the Compatibility renderer as the broad-device baseline; evaluate Vulkan Mobile as a separately validated high-end build only if its feature gains justify a second build flavor.
- Use baked lighting and visibility/occlusion-aware level construction where dynamic lighting is not essential.
- Prefer LOD, mesh reuse, instancing, texture atlases, compressed textures, and bounded particle counts over simply lowering all resolution.
- Profile before optimizing. Do not add paid SDKs, telemetry, online dependencies, or third-party assets without a clear need and license review.
- Keep single-player gameplay offline-first. Cloud services are optional and must not be required to launch or save locally.
- Treat AI-assisted asset generation as a production tool, not as a substitute for art direction, rig validation, animation review, and license/provenance checks.
