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
- Autoloads: `EventBus = res://scripts/event_bus.gd`, `SaveService = res://scripts/save_service.gd`, `GameManager = res://scripts/game_manager.gd` (in that order)

## Current architecture
- ChapterCatalog resolves chapter IDs to ChapterDefinition resources.
- Each ChapterDefinition selects a builder script and contains world configuration plus an ordered list of ObjectiveDefinition resources.
- ChapterDefinition validates metadata, world bounds, spawn/exit positions, builder assignment, objective IDs/conditions, and next-chapter references before loading.
- EventBus is the typed cross-system event contract. GameManager publishes authoritative state changes; consumers subscribe without requiring direct references between world objects.
- ObjectiveTracker is a chapter-owned CanvasLayer service. It renders objective progress and subscribes to EventBus puzzle, gate, and run-state events.
- Security cameras publish alerts through EventBus and do not retain a guard reference. The guard and audio director subscribe to shared noise events; checkpoint visuals subscribe to checkpoint events.
- LevelBuilder composes world entities and configures ObjectiveTracker; objective evaluation and HUD presentation are no longer implemented inside LevelBuilder.
- SaveService owns versioned disk serialization and chapter-scoped progress loading; GameManager remains the in-memory source of truth and delegates persistence.
- Main owns application-level input, pause UI, and shared services. ChapterLifecycle owns chapter validation, builder construction, teardown, and progression. GameManager owns run state; EventBus distributes typed events.
- Interactable defines the shared typed interaction API inherited by player-usable world objects.
- GuardStateMachine owns the guard's patrol, investigation, and chase state and validates all state transitions; Enemy consumes that state while retaining movement and capture behavior.
- PerceptionComponent remains a separate sensing component for directional vision and distance-based hearing.
- GuardMovementComponent owns horizontal locomotion, patrol boundaries, investigation steering, chase velocity, facing, and gravity integration. Enemy retains CharacterBody2D collision resolution and high-level behavior.
- GuardAlertPresenter owns the guard's alert HUD and sight-line visual feedback, keeping presentation independent from AI decisions.

## Chapter lifecycle service
- `ChapterLifecycle` is a main-scene child with an always-processing lifecycle so transition timers are not coupled to chapter pause state.
- It validates catalog references and ChapterDefinition before constructing a builder.
- It owns the active ChapterDefinition and LevelBuilder, emits typed load/transition signals, and rejects replacing a live builder without unloading it first.
- It tears down the old builder before loading the next chapter; Main mirrors the active references and retains only application UI/input responsibilities.

## Persistence service
- SaveService owns `ConfigFile` disk I/O and schema version 3.
- Chapter progress is loaded by chapter ID, with checkpoint bounds validation and legacy single-chapter save migration.
- Saving one chapter preserves other chapter sections and the global completed-chapter list.
- GameManager no longer reads or writes save files directly.

## World Event Bus contracts
- `run_state_changed(state)` — run lifecycle transitions, including caught and completed.
- `noise_emitted(position, loudness)` — player and physics noise consumed by the guard and audio director.
- `checkpoint_changed(position)` and `puzzle_flag_changed(id, value)` — persistent progression changes.
- `gate_state_changed(gate_id, is_open)` — world mechanism state for objective evaluation.
- `security_alert(position)` — camera detections delivered to the guard without a direct camera-to-guard reference.
- Publishers use `publish_*` methods; consumers subscribe to signals. Legacy GameManager signals remain available during migration.

## Current implemented gameplay and presentation
- Character movement, running, jumping, crouching, procedural animation, coyote time, jump buffering, and early ledge-mantle traversal.
- Pushable physics crate, pressure plate, animated security shutter, and reusable gate-control requests.
- Guard patrol, hearing/noise investigation, line-of-sight vision, chase, capture, and retry flow.
- Reusable GuardStateMachine with validated patrol/investigate/chase transitions, integrated as a child of StationGuard.
- Reusable GuardMovementComponent with patrol-boundary, investigation, chase, facing, and gravity operations, integrated as a child of StationGuard.
- Reusable GuardAlertPresenter for detection, investigation, hearing, caught, and clear-alert presentation states.
- Hiding cabinets and shared Interactable contract.
- Checkpoints and persistent chapter-scoped save data.
- Generator panel, auxiliary circuit breaker, power lamps, and security cameras.
- Cinematic director, chapter presentation, failure/completion overlays, ambient dust, procedural lighting, and procedural positional audio prototype.
- Automated Godot 4.7.2 headless import and chapter integration smoke test.

## Chapter 01 objective data
Chapter 01 currently declares three resources:
1. Restore the main generator — requires `station_generator_powered`.
2. Activate the auxiliary circuit — requires both main-generator and auxiliary-circuit puzzle flags.
3. Open the security shutter — observes the gate's live `open_state_changed` signal.
The tracker initializes from current saved puzzle flags and the gate's current state, so persisted progress is reflected when the chapter loads.

## Validation limits
The headless CI test checks resource loading, chapter validation, objective registration, the objective tracker's initialization, guard state-machine transition rules, guard movement behavior, alert presentation integration, player locomotion response, and core chapter object wiring. It does not validate the Windows renderer, audio output, visual quality, player input feel, collision tuning, or full gameplay. These still require manual testing in Godot 4.7.2 on the user's machine.

## Collaboration and safe Git workflow
The user works locally on Windows and expects changes to be committed to GitHub. Fetch current files and SHAs before every edit, use tabs for GDScript indentation, verify changed files after committing, and report actual commit SHAs. Never use destructive Git operations or overwrite local changes.

Pull updates only from a clean or intentionally preserved working tree:
```powershell
cd "E:\Game Development\ProjectZero_Godot_Prototype"
git status --short
git pull --ff-only origin main
git status --short
```
If `git status --short` reports local modifications, preserve or commit them before pulling; do not discard them to force synchronization. The fast-forward-only pull prevents Git from silently creating a merge commit when local and remote histories have diverged. Then open the project in Godot and press F5. If Godot reports an error, provide the complete error text so it can be fixed before adding more systems.


## Player movement physics models
- `scripts/player_motion_model.gd` owns horizontal acceleration, grounded braking/friction, and reduced airborne steering.
- `scripts/player_vertical_motion_model.gd` owns variable jump-height response, stronger falling gravity, and terminal fall-speed clamping.
- `scripts/player.gd` composes both models while retaining CharacterBody2D collision, input, traversal, and floor-state orchestration.
- `tests/smoke_test.gd` covers acceleration, braking, friction, air steering, jump release, fall gravity, terminal velocity, and player integration.


## Player landing response model
- `scripts/player_impact_model.gd` translates pre-collision downward velocity into a bounded recovery duration and body-compression magnitude.
- `scripts/player.gd` captures impact velocity before `move_and_slide()` resolves the floor collision, then passes the evaluated response to `PlayerVisuals`.
- `scripts/player_visuals.gd` applies the duration and compression to the procedural pose, keeping rendering independent from impact calculations.
- Smoke tests cover soft/hard response ordering, zero-impact minimums, upper clamping, non-finite input, and Player component integration.


## Cinematic player camera rig
- `scripts/player_camera_rig.gd` is a reusable Camera2D controller with smoothed velocity look-ahead, vertical framing, crouch-aware composition, impact-scaled shake, explicit snap control, and chapter camera limits.
- `CinematicDirector.get_actor_camera()` resolves the player's actual `PlayerCameraRig` node; the environment reveal no longer searches for a stale `Camera2D` node name.
- `scripts/player.gd` owns the camera node and supplies itself plus the active chapter bounds during configuration; the camera remains a presentation-only observer.
- `snap_to_target()` provides an explicit snap operation for future respawn and cinematic transitions.
- Smoke coverage checks the camera rig type, active camera state, and tracked actor reference.


## Chapter 01 depth and camera composition
- `scripts/station_depth_layer.gd` draws a deterministic industrial skyline behind the station's foreground architecture.
- The layer uses a 0.28 horizontal parallax factor and 900 px of overscan on both sides to avoid exposing empty edges at chapter camera limits.
- The headless smoke test validates the layer's type, parallax factor, and overscan width. It does not replace visual inspection on the target renderer.

## Player pose anticipation
- `PlayerVisuals` estimates horizontal acceleration from successive velocity samples and converts it into a bounded, smoothed torso/head weight shift.
- Positive acceleration leans the upper body into movement; deceleration counter-leans against the current facing direction to communicate inertia and braking.
- The pose layer remains presentation-only; `PlayerMotionModel` and `CharacterBody2D` continue to own movement and collision behavior.
- The integration smoke test checks both acceleration anticipation and braking counter-lean.


## Reusable player interaction sensing
- `scripts/interaction_sensor.gd` owns candidate discovery, range filtering, nearest-target selection, prompt resolution, and safe interaction dispatch.
- The sensor refreshes its candidate cache at a configurable interval (default 0.08 seconds) instead of scanning every physics frame; explicit interaction forces a fresh scan before dispatch.
- `scripts/player.gd` retains player input and HUD presentation but delegates interaction discovery and execution to its child InteractionSensor.
- The integration smoke test verifies sensor construction, empty-range behavior, configured range, nearest-target selection, prompt resolution, out-of-range rejection, and Player ownership. A deterministic test interactable lives under `tests/fixtures/`.


## Autoload configuration regression guard
- The integration smoke test reads the three required entries directly from ProjectSettings and verifies their canonical script paths: EventBus, SaveService, and GameManager.
- It also verifies that each referenced script resource exists. This catches a project.godot configuration drift before gameplay integration tests begin.

## Chapter data validation hardening
- `ChapterDefinition.validate_definition()` now validates that world, save, and camera bounds are finite/positive and that save/camera rectangles remain inside the playable world.
- Spawn and exit positions, floor height, all configured gameplay object positions, hiding spots, lamps, and security cameras are checked against world bounds before a builder is instantiated.
- Cinematic zoom, durations, trigger radius, one-shot flag, and reveal-noise settings are validated before chapter loading.
- Smoke coverage includes invalid gameplay placement and camera bounds, in addition to the valid Chapter 01 resource.
