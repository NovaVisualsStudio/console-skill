# Nova Ancient Warrior - Galaxy A12 Android Acceptance Plan

Status: device target approved; physical-device measurements not yet recorded.
Project branch: `nova-full-campaign-polish`
Reference device: Samsung Galaxy A12, model SM-A125F
Requested visual target: High
Engine baseline: Godot 4.7.2

## 1. Device profile and uncertainty

The SM-A125F family is associated with the MediaTek Helio P35 platform and PowerVR GE8320-class graphics, with a 720 x 1600, 60 Hz display. Samsung's regional SM-A125F listings show different memory/storage configurations; the exact RAM and storage of the test handset must be read from the handset before setting memory budgets. Do not substitute specifications for another Galaxy A12 variant.

Record from the actual phone before benchmarking:
- Android version and One UI build;
- RAM installed and free RAM before launch;
- free internal storage;
- battery health/charge and whether battery saver is disabled;
- exact GPU/driver if available from a device-info utility.

## 2. Meaning of High on this device

High is the requested visual-quality target, not a claim that every expensive effect can run simultaneously at 60 FPS. Preserve detailed materials, readable lighting, good character silhouettes and combat effects first. Scale render resolution, shadow quality/distance, glow, particles and post-processing only when measurements show a bottleneck.

Current project facts requiring validation:
- Android renderer is configured as Godot GL Compatibility;
- Android viewport is configured as 1280 x 720;
- mobile profile currently enables glow and key-light shadows and sets a 60 FPS cap;
- no physical-device performance measurements are committed yet.

Do not change renderer or force the High preset globally from editor screenshots alone. Benchmark Compatibility first; compare Mobile renderer only in a separate controlled build if the device/Godot version supports it reliably.

## 3. Benchmark scene

Use one repeatable scene containing:
- player and full touch HUD;
- three ordinary enemies and one boss;
- representative level geometry/materials;
- shadows, particles, combat hit effects and ambient audio;
- a repeatable combat loop with identical camera movement and enemy count.

Keep the scene, camera path, device orientation, brightness, power mode and test duration constant between runs.

## 4. Test sequence

1. Clean install; first launch; permission and offline-launch check.
2. Idle scene for 3 minutes to establish baseline.
3. Repeatable combat scene for 10 minutes.
4. Continuous mixed combat and camera movement for at least 20 minutes to expose thermal throttling.
5. Pause/resume, background/foreground, screen lock/unlock and app relaunch.
6. Save, force-close, relaunch and verify checkpoint/progression.
7. Touch-control test: simultaneous movement + camera + attack/dodge/block; check missed or stuck inputs.
8. Repeat the run after changing only one graphics variable at a time.

## 5. Metrics and provisional acceptance gates

Record actual values; never fill these with estimates:
- average FPS, 1% low FPS and frame-time spikes;
- peak and steady-state RAM, loading time and storage growth;
- thermal state/temperature if the phone exposes it, and FPS degradation over time;
- touch response, missed inputs and camera jitter;
- crash, ANR, visual corruption, audio dropouts and save failures.

High-tier goal: stable 60 FPS where sustained device performance permits. If it does not, preserve High visual assets and tune the most expensive runtime effects individually. A stable 45 FPS profile may be evaluated as an intermediate fallback; stable 30 FPS is the minimum fallback for a demanding sustained scene, not a reason to claim High/60 acceptance. Any fallback must be documented with measured before/after results.

Release gate for this device:
- install and launch the signed test APK;
- complete a full 20-minute benchmark without crash/ANR or save corruption;
- demonstrate stable touch controls and correct combat feedback;
- record the exact APK SHA-256, commit SHA, test date, device build and benchmark measurements;
- rerun the relevant automated Godot and Android export checks on the same commit.

## 6. Current limitations / next engineering work

- CI and headless scene boot are not substitutes for a real Galaxy A12 run.
- The existing 1280 x 720 mobile viewport is higher than the handset's 720 x 1600 portrait pixel dimensions in one axis; confirm actual landscape scaling and GPU cost in the exported game. Consider a configurable 0.75–1.0 3D render scale while keeping HUD/UI crisp.
- Add an in-game performance overlay or reproducible logging for FPS/frame time, scene label and quality preset; avoid permanent verbose logging in release builds.
- Add Low / Balanced / High settings with independent controls for render scale, shadow atlas/distance, glow and particle density. Keep the user's requested High profile available, but allow automatic fallback after measured sustained frame-time/thermal failures.
- Profile texture memory, animation skinning, enemy AI and overdraw before increasing asset complexity.
- The user must install and run the APK on the physical phone and provide the resulting measurements or screenshots; hosted CI cannot perform this handset test.

## 7. Safety of changes

This document records a test plan only. It does not assert that the APK was installed or that the phone was benchmarked. No renderer, gameplay code, signing settings, repository permissions or secrets are changed by this plan.
