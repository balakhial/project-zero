# PROJECT ZERO — Project Context

Last updated: 2026-11-29

## Purpose and creative direction
PROJECT ZERO is an original 2D cinematic puzzle-platformer prototype built with Godot 4. Its intended presentation is a restrained, atmospheric silhouette style inspired by the mood, lighting, framing, and environmental storytelling of cinematic puzzle-platformers such as INSIDE. The project must remain an original work: do not copy proprietary characters, assets, levels, or exact compositions.

## Development environment
- Engine: Godot 4.7.2 stable
- OS: Windows 10
- Renderer: Compatibility / OpenGL 3.3
- GPU: Intel UHD Graphics 730
- Local project directory: `E:\Game Development\ProjectZero_Godot_Prototype`
- Git repository: `https://github.com/balakhial/project-zero`
- Main branch: `main`
- Main scene: `res://scenes/main.tscn`
- Autoload: `GameManager = res://scripts/game_manager.gd`

## Current implemented systems
The repository's README and current source establish these existing systems:
- Data-driven Chapter 01 definition and procedural assembly of the station environment.
- Character movement, running, jumping, crouching, and procedural character animation.
- Pushable physics crate, pressure plate, and animated security shutter.
- Guard patrol, hearing/noise investigation, line-of-sight vision, chase, capture, and retry flow.
- Hiding cabinets and a shared interactable contract for nearby objects.
- Checkpoints and persistent chapter-scoped save data in `user://project_zero_save.cfg`.
- Persistent puzzle flags, reusable levers, and gate-control requests.
- Generator panel, circuit breaker, power lamps, and security cameras.
- Chapter exit/completion, cinematic director, chapter title presentation, letterbox bars, and failure/completion overlays.
- Ambient dust particles and environmental presentation.
- Procedural cinematic lighting director with generated radial GradientTexture2D light pools, subtle overhead fixture flicker, and a pulsing security-alarm glow.
- Runtime procedural spatial audio prototype driven by the shared GameManager noise signal; currently supplies short generated impact tones for footsteps and moving props.
- Central GameManager for run state, failure, completion, restart, and save/progress persistence.
- Pause/resume overlay owned by the main scene; the main input layer and pause UI remain active while gameplay nodes use pausable process mode.

## Player character visual work
- `scripts/player.gd` owns movement, physics, crouching, pushing, interactions, hide behavior, and traversal state.
- `scripts/player_visuals.gd` draws the protagonist procedurally in Godot rather than relying on a temporary sprite.
- The current character is a side-profile teenage-boy silhouette with dark hair, muted olive outerwear, charcoal trousers, and boots.
- Procedural poses include idle, walking, crouching, pushing/bracing, jumping ascent, falling, landing compression, and footstep dust.
- Keep the visual style subdued and readable against dark environments. Maintain separation between gameplay logic and visual drawing.

## Latest traversal feature: ledge mantle
The latest source change adds an early ledge-mantle implementation:
- Space attempts a mantle before a normal grounded jump when the character is not crouching.
- The player casts a vertical ray in front of the character and checks for an upward-facing ledge within a height range of 20–132 pixels.
- Before committing to the mantle, a horizontal ray now verifies a vertical face beneath the ledge top and checks that its normal faces against the player's travel direction. This reduces false positives from flat floor surfaces.
- A capsule clearance query checks the target position.
- During a 0.30-second smoothstep movement, the player collision shape is temporarily disabled and then restored.
- If the run becomes inactive or a cinematic lock is applied during the mantle, the move is cancelled, the player returns to the starting position, and collision is restored.
- The visual script receives a climbing flag and blends the arms/upper body into a climbing pose.
- A GDScript type-inference error involving the ray hit dictionary was fixed by explicitly typing the ledge position and height.
- Jump buffering (0.13 seconds) and coyote time (0.11 seconds) have been added to make jumps more forgiving.
- Crouch release now checks three upward rays above the character. If a low ceiling blocks standing clearance, the character stays crouched; the capsule only returns to standing dimensions when clearance is available.

Important: mantle, low-ceiling clearance, coyote time, and jump buffering are implemented in source but have NOT yet been confirmed in the user's local Godot runtime. Its ray origin/target geometry, ledge detection, collision restoration, and clearance behavior still need hands-on testing. Do not describe it as runtime-validated.

## Latest relevant source identifiers
- `scripts/player.gd` blob SHA at the previous handoff: `940d738274c0d6a4063733f8c48a4d46b1f5017b` (subsequently updated; fetch current SHA before edits)
- `scripts/player_visuals.gd` latest known blob SHA: `8a2e56fcd0d04ec48237d3941e4ec92940103a4b`
- `scripts/level_builder.gd` previous inspected blob SHA: `1d5cc2528641cec7317e2af8c8f6edd26b9fb211` (subsequently updated; fetch current SHA before edits)
- `project.godot` blob SHA: `7f8e441fa3558977a2d92e40ff0418fcc7c961ea`
- Last mantle-related fix commit: `21b02949a7c6b16e18cc18e63bd5b2b981f7b4d8`
- Earlier mantle implementation commits: `13c41fef8d9acccf486620ec01ac06cc03ff6628`, `c42309ee61620232d5ecf3ffcd6e6f661061a6dc`, `af7b01700f4897e4725d840aa5624e0102ca1b12`
- Earlier character animation commits include `cbfaffd0bd49b1c1cdc37c5f78356bcf2f5169f4`, `b761cc4749a7f27cff0e71889c4b8d1ad4c882f8`, `17171a01d5ee869fb871e08317b7f7af328eb891`, and `e36312db6de7889b6d6e9c50da88ffc852d4b27c`.

These are historical identifiers from the development handoff. Always fetch current files and SHA before editing; do not assume these SHAs remain current after later commits.

## Next development priorities
1. Ask the user to run the latest project in Godot and report any parser/runtime errors or mantle behavior problems. Fix reported errors before adding more systems.
2. Validate mantle on both existing raised platforms and ordinary floor edges. Refine ray placement, ledge-top determination, target offset, clearance test, and collision restoration if needed.
3. Test the newly added low-clearance beam and crouch/stand transitions; refine the ray clearance check if necessary.
4. Validate mantle on both existing raised platforms and ordinary floor edges. Refine ray placement, ledge-top determination, target offset, clearance test, and collision restoration if needed.
5. Improve traversal feedback: clear climbing/landing poses, reliable interaction prompts, and consistent collision/physics transitions.
6. Continue building reusable environmental puzzle and stealth systems, then move from procedural blockout toward original art, lighting, sound, and level polish.
7. Keep chapter content data-driven so future chapters can reuse the player, AI, interaction, save, and cinematic systems.

## Collaboration and safe Git workflow
The user works locally on Windows and expects changes to be committed to GitHub. For every repository change:
1. Fetch the current target file from `main` and obtain its current blob SHA.
2. Make the smallest safe change. Preserve unrelated user work.
3. Use tabs for GDScript indentation.
4. Update an existing file with its freshly fetched SHA, or create a new file if absent.
5. Fetch the changed file again to verify its committed contents.
6. Report the actual commit SHA returned by GitHub; never invent one.
7. Do not claim the local Godot runtime was tested unless it truly was.

Never use destructive Git operations such as `git reset --hard`, `git clean`, broad restore operations, or deleting stashes. Do not overwrite user-local changes.

To pull the latest main branch in PowerShell:
```powershell
cd "E:\Game Development\ProjectZero_Godot_Prototype"
git pull origin main
```

Then open the project in Godot and press F5. The user should report the complete error text if Godot shows an error.


## Development update — 2026-11-29
- Added crouch clearance protection in `scripts/player.gd`: three upward ray checks prevent the player from standing into a low ceiling.
- Added coyote time (0.11 s) and jump input buffering (0.13 s) in `scripts/player.gd`.
- Updated README controls/feature summary to reflect the traversal work.
- These changes are committed to GitHub but remain unverified in the user's local Godot runtime.


## Development update — 2026-11-29 (continued)
- Added a dedicated low-clearance beam near the start of Chapter 01 in `scripts/level_builder.gd`, with a warning sign so crouch-under traversal can be exercised in the actual level.
- The beam underside is positioned to clear the crouched capsule while intersecting the standing capsule; the player's upward clearance rays should prevent standing beneath it.
- Added the low-clearance test to README. This geometry and its interaction with the player remain unverified in Godot runtime.


## Pause system — 2026-11-29
- Escape toggles a pause overlay while the run is active.
- The overlay provides Resume and Restart Checkpoint actions; R remains available as a restart shortcut.
- Main scene input and pause UI use always-process mode, while the level builder and its gameplay descendants use pausable mode so physics, enemies, and cinematics freeze together.
- Pause behavior is committed but still requires runtime verification in the user's Godot build.


## Audio architecture — 2026-11-29
- Added `scripts/audio_director.gd` as a scene-owned service, not an autoload, so its lifetime follows the active chapter.
- The director subscribes to `GameManager.noise_emitted`, generates short mono 16-bit WAV tones at runtime, and plays them through positional AudioStreamPlayer2D voices with distance attenuation.
- Voice count is capped to avoid unbounded node growth; the director is pausable with the gameplay world.
- Current sound is intentionally a functional placeholder tone, not final authored sound design. Runtime audio playback and GDScript API compatibility still need verification in Godot 4.7.2.


## Cinematic lighting — 2026-11-29
- Added `scripts/lighting_director.gd`, instantiated by `LevelBuilder._make_atmosphere()`.
- Eight warm-neutral overhead PointLight2D fixtures use generated radial GradientTexture2D textures; fixture energy varies subtly over time.
- A separate red PointLight2D near the gate/security alarm pulses independently as a visual warning cue.
- The director is a child of LevelBuilder, so it follows gameplay pause/process lifetime.
- The implementation uses no external texture assets and disables dynamic shadows for compatibility/performance. Visual balance and GradientTexture2D/PointLight2D runtime behavior must still be checked in Godot 4.7.2 Compatibility renderer.


## Power-reactive lighting — 2026-11-29
- `LightingDirector.configure(generator, breaker)` subscribes to the existing `power_changed` and `circuit_changed` signals.
- The first four overhead PointLight2D fixtures follow generator power; the final four follow the auxiliary circuit state.
- The red alarm glow only pulses while the auxiliary circuit is active.
- Initial state is read from the devices at setup, so persisted generator/circuit puzzle flags are reflected without waiting for another interaction.
- This keeps the lighting system decoupled from puzzle implementation: it observes public signals and does not mutate power devices.


## Live objective tracker — 2026-11-29
- `Gate` now emits `open_state_changed(is_open)` only when its aggregate open state actually changes.
- `LevelBuilder` subscribes to `GameManager.puzzle_flag_changed` and the gate state signal, then refreshes the chapter HUD.
- HUD reports generator online/offline, auxiliary circuit active/inactive (including the main-power dependency), and security shutter open/closed.
- Initial HUD state is refreshed after the chapter has been assembled, so save data is reflected immediately.
- This is a read-only presentation layer; it does not change puzzle rules or gate access conditions.


## Security-camera initialization — 2026-11-29
- Chapter assembly now creates the guard before initializing the auxiliary circuit's security cameras.
- Each camera receives the already-initialized `StationGuard` node directly during configuration; camera power continues to follow the circuit-breaker signal.
- This removes the previous temporary null guard reference and makes the camera-to-guard dependency explicit. Runtime detection and visibility still require in-engine testing.


## Automated validation pipeline — 2026-11-29
- Added `.github/workflows/godot-validation.yml` for pushes and pull requests targeting `main`, plus manual dispatch.
- CI installs Godot 4.7.2 (non-.NET), runs a headless editor import/script-parse pass, then starts the configured main scene for 120 headless iterations.
- This is a startup/import smoke test only. It cannot verify rendered lighting, keyboard feel, collision tuning, audio output, or visual quality on the user's Windows/Intel Compatibility-renderer setup.


## Chapter integration smoke test — 2026-11-29
- Security cameras receive stable names (`SecurityCamera_01`, etc.) so chapter tooling and tests can inspect them without depending on child order.
- Added `tests/smoke_test.gd`, which instantiates the real main scene and verifies player/guard groups, required puzzle nodes, generator-to-breaker power state, camera-to-guard references, and camera circuit state.
- Updated GitHub Actions to run this integration test after editor import instead of relying only on a timed scene launch.
- Headless integration checks do not replace manual Windows Compatibility-renderer, input, physics, and visual testing.


## Multi-chapter architecture — 2026-11-29
- Added `scripts/chapter_catalog.gd` as a central registry of chapter IDs to ChapterDefinition resources.
- Added an exported `builder_script` contract to ChapterDefinition. Each chapter can now choose its own Node2D builder while retaining the shared main-scene services.
- Added ChapterDefinition validation for identity, positive world/save/camera bounds, spawn and exit containment, builder assignment, and self-referencing next-chapter IDs.
- Refactored `main.gd` to resolve the requested chapter ID through ChapterCatalog, validate the resource, configure GameManager, and instantiate the declared builder.
- Chapter 01 explicitly assigns the existing station LevelBuilder. The current content remains unchanged; this is a foundation for distinct future chapter builders, not a Chapter 02 implementation.
- Expanded the headless integration test to cover catalog lookup, unknown IDs, definition validation, and active chapter selection.


## Chapter progression — 2026-11-29
- Added ChapterCatalog validation for next-chapter references. Unknown IDs and self-transitions are rejected before loading.
- Main scene now supports chapter completion flow: after the completion beat, it disposes of the active chapter builder and loads the registered next chapter through the same validated loader.
- Shared main-scene services (audio director, pause layer, input bindings) remain alive across transitions; GameManager reloads chapter-scoped checkpoint and puzzle data when the chapter ID changes.
- An empty next-chapter ID is an explicit end-of-build marker. Chapter 01 currently has no next chapter, so its existing completion behavior remains unchanged.
- Integration smoke test checks valid and invalid next-chapter references.


## Shared interaction contract — 2026-11-29
- Added `Interactable` base class as the typed contract for world objects usable by the player.
- Lever, hiding cabinet, generator panel, and auxiliary circuit breaker inherit the shared base.
- Player discovery and invocation now use the contract rather than method-name duck typing.
- Hiding cabinet validates that the interacting actor is a CharacterBody2D before attempting to hide it.
- Smoke test checks that all registered interactables implement the common contract.
