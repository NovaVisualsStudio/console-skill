# Nova Ancient Warrior — Android Compatibility and Quality Strategy

Status: approved product target; implementation and device-matrix validation remain open.
Branch baseline: `799de1c076e8175c1bc02aac46a7831fcc833399`
Engine baseline: Godot 4.7.2
Product goal: broad Android reach without treating the weakest supported device as the visual ceiling.

## 1. Compatibility promise

Do not promise support for every Android device. Android hardware, GPU APIs, drivers, memory limits and vendor modifications vary too widely for a universal guarantee.

The release target is a tested support matrix:
- Legacy compatibility tier: Android 7.0 / API 24 and later, on devices whose GPU exposes OpenGL ES 3.0 and whose CPU ABI is packaged.
- Modern performance tier: Android 9.0 / API 28 and later, on devices with a supported Vulkan 1.0 GPU and suitable memory/performance.
- Maintain both `armeabi-v7a` and `arm64-v8a` while the legacy tier remains supported. Keep arm64 mandatory for modern store distribution.
- Re-evaluate the minimum OS and ABI policy before each major release using crash, install and active-device evidence.

These are engine/platform eligibility floors, not a claim that every device at those floors can run every scene at High quality.

## 2. Rendering architecture

The current project selects Forward+ for desktop and GL Compatibility for mobile. This is a broad-coverage baseline, but it is not sufficient evidence of a premium high-end Android presentation.

Before production release, evaluate two controlled Android render targets from the same gameplay/content branch:
1. Compatibility target: OpenGL ES 3.0, broad device reach, conservative GPU cost and graceful quality scaling.
2. Modern target: Godot Mobile renderer / Vulkan for supported devices, enabling richer lighting, shadows and post-processing where the hardware supports them.

Do not assume a single APK can switch renderer backends dynamically. Confirm Godot 4.7.2 runtime/export behavior first. If renderer fallback cannot be selected safely at runtime, produce separately validated export variants or choose one renderer only after a documented trade-off review. Never silently strand devices without a supported renderer.

Keep gameplay rules, save format, controls, level content and progression identical between render targets. Only rendering and hardware-budget policies may differ.

## 3. Quality tiers

Expose Low, Balanced and High presets. High is the product's visual target on capable devices, not a universal default.

- High: highest validated render scale, richer shadows, material detail, particles, post-processing and effects; target stable 60 FPS on high-tier devices.
- Balanced: retain character/material quality and combat readability while reducing expensive render scale, shadow distance/resolution, particles and post-processing; target stable 45–60 FPS where hardware allows.
- Low: preserve full gameplay, enemy count, animation timing, audio cues and level content; reduce GPU/CPU cost through render scale, shadows, particles, LOD and effect density; target stable 30 FPS on the minimum tested tier.

Never slow combat simulation or animation timing to meet an FPS target. Do not remove enemies, hit feedback, gameplay mechanics or story content as a performance shortcut.

## 4. Android platform and store policy

- Set and verify an explicit `minSdkVersion`; target API level is a separate setting and must not be mistaken for the minimum supported Android version.
- For Google Play submissions on the current 2026 policy date, new apps and updates must target Android 16 / API 36 or higher. Confirm the policy again at release time.
- The Godot 4.7 Android export guide documents its SDK toolchain baseline; CI must record the actual SDK/build-tools and manifest values used by each artifact.
- Produce a Play-ready AAB using a Gradle export where required, plus a separately signed APK for controlled sideload testing.
- Never commit signing keys or passwords. Keep debug signing ephemeral and release signing in protected secrets or an external secure signing process.

## 5. Required device matrix

Select representative physical devices by capability, not brand alone:
- Legacy OpenGL ES 3.0 / ARMv7 device.
- Entry-level modern Android / ARM64.
- Mid-range Vulkan / ARM64.
- High-end Vulkan / ARM64.
- At least one recent Android release and one oldest supported Android release.

For each row, record exact model, Android/API, ABI, GPU/driver, RAM, renderer variant, install result, cold/warm launch, crash/ANR, average FPS, 1% lows, frame-time spikes, memory, thermal degradation, touch latency, audio and save/reload.

Emulators and CI validate packaging and logic; they do not replace physical GPU/thermal/input testing.

## 6. Automated release gates

For every candidate commit:
1. Clean Godot import and headless main-scene boot.
2. All deterministic gameplay/save/campaign/render-profile tests.
3. Export each supported Android renderer/ABI variant.
4. Verify APK/AAB structure, package ID, minSdk, targetSdk, ABI contents and signing.
5. Run static asset checks: texture dimensions/formats, mesh/animation import, audio formats, duplicate/unused assets and license provenance.
6. Publish checksums and artifact metadata.
7. Run physical-device smoke and sustained-load matrix before release.

CI green means the tested automation passed. It does not certify broad Android compatibility or premium visual quality.

## 7. Release acceptance

A release candidate is not complete until:
- every declared Android tier has at least one passing physical device;
- no unresolved install blocker, crash/ANR, save corruption or input blocker remains;
- High tier sustains its declared performance target without unacceptable thermal collapse;
- Balanced and Low remain visually coherent and preserve identical gameplay;
- all levels, bosses, animation, audio, localization and accessibility checks pass;
- Play policy, signing, privacy disclosures, licenses and update/rollback behavior are verified.

## 8. Current known gaps

At the baseline commit, the project has one Android renderer selection (GL Compatibility), an Android viewport configured to 1280x720, and a debug export preset containing ARMv7 and ARM64. The export preset does not explicitly document minSdk/targetSdk or a Play-ready AAB release flow. These must be implemented and verified before making a broad compatibility or store-readiness claim.

The current production plan still identifies the game as a prototype: all three chapter themes reuse one arena scene, the hero is stylized low-poly, and authored exploration levels, narrative voice/cinematics and physical-device performance evidence remain incomplete.

## 9. Working rule

Optimize for a premium experience across a clearly declared and tested device matrix—not an impossible promise of identical maximum graphics on every Android phone. Never mark a tier supported based only on API compatibility or a successful CI export.
