# PROJECT ZERO

An original 2D cinematic puzzle-platformer prototype built with Godot 4.

## Current milestone — Chapter 01: The Silent Station
- Data-driven chapter definition resource for chapter identity, world dimensions, spawn/exit points, camera/save bounds, and objective text
- Chapter-specific objective resources validated before world assembly and rendered by a reusable ObjectiveTracker outside LevelBuilder's gameplay logic
- Cinematic station blockout with distant tunnel and signage
- Procedural industrial skyline depth layer with camera-relative parallax and horizontal overscan to keep the backdrop continuous across the chapter
- Player movement, jump, crouch, and procedural movement poses
- Acceleration-based player locomotion with grounded braking/friction and reduced airborne steering through a reusable PlayerMotionModel
- Variable-height jumping, stronger falling gravity, and capped terminal fall speed through a reusable PlayerVerticalMotionModel
- Pushable physics crate
- Pressure plate that opens an animated security shutter
- Patrol guard with directional vision, line-of-sight checks, chase behavior, and caught/retry loop
- Reusable PerceptionComponent separates line-of-sight vision and distance-based hearing queries from guard AI decisions
- GuardStateMachine owns patrol, investigation, and chase state transitions and rejects invalid transitions
- GuardMovementComponent encapsulates patrol bounds, investigation steering, chase velocity, facing, and gravity while leaving collision resolution on CharacterBody2D
- GuardAlertPresenter isolates the guard alert HUD and directional sight-line presentation from AI decisions and movement
- Crouching reduces the guard's detection range and footstep noise
- Running footsteps and a moving crate emit noise that can attract the guard
- The guard investigates sounds before returning to patrol if it finds nothing
- Reusable interaction contract: nearby targets expose `can_interact`, `get_interaction_prompt`, and `interact`; the player selects the nearest valid target
- Contextual on-screen interaction prompt, with cabinet hiding implemented through the shared contract
- Two reusable cabinet hide spots let the player break line of sight and escape an active chase
- Reusable checkpoint beacon with persistent save data; the latest activated respawn position survives scene reloads and game restarts
- Versioned, chapter-scoped save data stored in Godot's `user://project_zero_save.cfg` location, separate from project files
- Persistent puzzle flags for reusable devices such as auxiliary levers
- Completed-chapter tracking ready for a future chapter unlock flow
- Reusable lever interaction with independent gate-control requests, allowing multiple puzzle devices to control one gate without overwriting each other
- Chapter exit trigger and completion state
- Central EventBus autoload for typed cross-system gameplay events; GameManager remains the authoritative run/progress state owner
- Dedicated SaveService autoload for versioned chapter-scoped persistence; GameManager owns in-memory run state
- Central GameManager autoload for run state, failure, completion, and restart
- Reusable cinematic director with chapter title cards, animated letterbox bars, and centralized failure/completion overlays
- Chapter presentation is isolated from world assembly so future chapters can reuse the same cinematic layer
- Procedural cinematic lighting: soft overhead light pools, subtle fixture flicker, and a pulsing security-alarm glow
- Lighting responds to generator and auxiliary-circuit state; main and auxiliary zones illuminate independently
- Subtle ambient dust particles
- Central procedural spatial audio director creates subdued positional sounds for player footsteps and moving physics props from gameplay noise events

## Requirements
- Godot 4.3 or newer (standard build, no .NET required)

## Run
1. Clone or pull this repository.
2. Open Godot and import `project.godot`.
3. Press **F5** to run the project.

## Controls
- **A / D** or **Left / Right**: Move
- **Space** or **W**: Jump
- **C**, **S**, or **Down**: Crouch / move quietly
- **E**: Enter or leave a nearby hiding cabinet; operate nearby levers
- **Esc**: Pause / resume the game
- **R**: Restart the chapter from the latest saved checkpoint

## First chapter
Push the metal crate onto the floor pressure plate to open the security shutter. Move through the guard corridor; crouching reduces the guard's detection range, and press E beside a cabinet to hide and break pursuit. Reach the illuminated exit at the far end of the station. Being caught restarts the chapter from the latest activated checkpoint.

## Project structure
- `scenes/` — chapter scene entry points
- `resources/chapters/` — reusable chapter definition resources
- `resources/objectives/` — chapter-specific objective resources
- `scripts/chapter_definition.gd` — exported chapter metadata, objective list, and world configuration
- `scripts/objective_definition.gd` — reusable objective data and validation
- `scripts/objective_tracker.gd` — independent objective HUD and completion-state evaluation
- `scripts/main.gd` — application input, pause UI, and shared service lifetime
- `scripts/chapter_lifecycle.gd` — chapter validation, construction, teardown, unload notifications, and automatic transitions
- `scripts/level_builder.gd` — chapter world composition
- `scripts/event_bus.gd` — typed publish/subscribe contracts for run state, noise, checkpoints, puzzle flags, gate state, and security alerts
- `scripts/save_service.gd` — versioned ConfigFile serialization, legacy-save migration, bounds validation, and chapter-scoped progress
- `scripts/game_manager.gd` — global run state, event publication, and restart flow
- `scripts/player.gd` — player physics orchestration, traversal, crouch, pushing, and generic interaction discovery
- `scripts/player_motion_model.gd` — deterministic grounded/airborne acceleration, braking, and friction model
- `scripts/player_vertical_motion_model.gd` — variable jump-height, fall-arc, and terminal-velocity model
- `scripts/enemy.gd` — guard movement, patrol/investigation/chase behavior, and capture execution
- `scripts/guard_state_machine.gd` — validated guard AI states and legal transition rules
- `scripts/guard_movement_component.gd` — reusable guard locomotion, patrol boundaries, steering, and gravity
- `scripts/guard_alert_presenter.gd` — guard alert HUD and directional sight-line presentation
- `scripts/perception_component.gd` — reusable line-of-sight vision and distance-based hearing queries for actors
- `scripts/chapter_exit.gd` — chapter completion trigger
- `scripts/checkpoint.gd` — reusable checkpoint trigger and activation visuals
- `scripts/lever.gd` — reusable interactable lever with state signal and target-device configuration
- `scripts/hide_spot.gd` — reusable hiding cabinet, occupancy logic, and interaction contract implementation
- `scripts/crate.gd` — reusable pushable physics crate with noise emission
- `scripts/pressure_plate.gd` — reusable weight-sensitive trigger
- `scripts/gate.gd` — animated security shutter
- `assets/` — original art, audio, and fonts (to be added)

## Collaboration
Pull the latest changes with `git pull origin main`. Keep commits small and descriptive.

## Player locomotion model
Horizontal movement uses a dedicated deterministic motion model rather than snapping directly to the requested speed. Ground acceleration, direction-reversal braking, release friction, and weaker airborne steering are independently tuned; CharacterBody2D remains responsible for collision resolution. The horizontal and vertical motion models are covered by headless smoke tests.

## Traversal improvements
- Buffered jump input and a short coyote-time window make platforming more forgiving.
- The player can remain crouched beneath low ceilings; releasing crouch only restores the standing capsule when three upward clearance checks find enough room.
- Space attempts the ledge-mantle move before a regular jump when appropriate.
- Mantle detection confirms a vertical ledge face as well as a walkable top surface; an interrupted mantle restores the player's collision shape.

## Low-clearance traversal test
The opening stretch now contains a low overhead beam. Hold **C** (or **S / Down**) to crouch and pass beneath it; release crouch after clearing the beam to stand again.

## Audio prototype
The current audio layer synthesizes short, spatialized impact tones at runtime for footsteps and moving props. It uses no external audio assets yet; dedicated original ambience, footsteps, machinery, and guard sounds remain a later content pass.

## Procedural lighting prototype
Chapter 01 creates overhead light pools and a security-alarm glow from GradientTexture2D resources at runtime. The lighting director animates restrained fixture variation and an alarm pulse without external texture assets. Visual tuning remains part of the art pass.

### Power-reactive lighting
The first four overhead pools follow main generator power; the remaining four and the red alarm glow follow the auxiliary circuit.

### Data-driven objective system
Each chapter can declare an ordered array of ObjectiveDefinition resources. ChapterDefinition validates objective IDs and completion conditions before assembly. ObjectiveTracker owns the HUD, observes persistent puzzle-flag changes, and can observe external world state such as the security shutter signal. LevelBuilder only creates and configures the tracker; it no longer contains objective evaluation or HUD presentation logic.

### Persistence service
`SaveService` owns disk I/O and schema/version validation for `user://project_zero_save.cfg`. It loads progress for the active chapter, validates checkpoint bounds, migrates legacy single-chapter checkpoint data, and preserves progress for other chapters. GameManager remains the in-memory source of truth and delegates persistence instead of handling ConfigFile directly.

### World Event Bus
`EventBus` is an autoload registered before `GameManager`. GameManager publishes authoritative run, checkpoint, puzzle-flag, and noise changes while retaining its legacy signals for compatibility. The guard and spatial audio director subscribe to noise events; the objective tracker subscribes to puzzle, gate, and run-state events; checkpoints subscribe to checkpoint events. Security cameras publish alerts without holding a guard reference, so world systems communicate through event contracts instead of direct object dependencies.

## Automated Godot validation
GitHub Actions installs Godot 4.7.2, imports the project and parses resources in headless mode, then runs the chapter integration smoke test. CI validates initialization wiring, not visual presentation or moment-to-moment gameplay on the target Windows machine.

## Multi-chapter architecture
- `scripts/chapter_catalog.gd` is the central registry for available chapter resources.
- Each ChapterDefinition selects its own builder script.
- Chapter definitions validate identity, bounds, spawn/exit positions, builder assignment, objective definitions, and next-chapter references.
- `main.gd` resolves a chapter by ID through the catalog and instantiates the declared builder.
- Chapter progression disposes of the previous builder while retaining main-scene services.
- Chapter unload emits a lifecycle event after deferred deletion completes; Main clears its mirrored chapter references, preventing stale pointers during transitions.

## Actor perception component
`PerceptionComponent` is a reusable child component that evaluates directional line-of-sight vision and distance-based hearing. The guard consumes its sensing results while retaining responsibility for movement, patrol, investigation, chase, and capture execution. `GuardStateMachine` separately owns the high-level patrol, investigation, and chase state and validates legal transitions. `GuardMovementComponent` owns patrol-boundary handling, horizontal steering, facing, and gravity integration; the CharacterBody2D still resolves collisions through `move_and_slide()`. `GuardAlertPresenter` owns the alert label and sight-line colors/geometry, keeping visual feedback out of the guard's decision code. These components can be reused independently by future AI actors.

## Shared interaction contract
All player-usable world objects inherit `Interactable` and implement the same typed API: `can_interact(actor)`, `get_interaction_prompt(actor)`, and `interact(actor)`. New interaction objects should extend `res://scripts/interactable.gd`.

## Player impact response
- `scripts/player_impact_model.gd` maps landing velocity to a bounded recovery duration and body-compression amount.
- `scripts/player.gd` captures downward velocity immediately before floor collision resolution and passes the evaluated response to the visual layer.
- `scripts/player_visuals.gd` animates impact-scaled compression and recovery without coupling drawing code to physics calculations.
- `tests/smoke_test.gd` covers soft and hard landings, clamping, non-finite input, and Player integration. The smoke runner also has a 45-second watchdog so stalled integration runs fail with a clear timeout instead of hanging indefinitely.

## Cinematic player camera
- `scripts/player_camera_rig.gd` owns camera activation, world limits, smoothed horizontal velocity look-ahead, vertical motion framing, crouch-aware composition, impact-triggered shake, and snap controls.
- `scripts/player.gd` creates and configures the camera rig rather than embedding camera tuning in player setup.
- The camera reads actor motion but does not own or modify gameplay physics. `snap_to_target()` is available for future checkpoint/cutscene transitions.
- `tests/smoke_test.gd` verifies camera script availability, active-camera state, and target ownership.


## Player movement anticipation
`PlayerVisuals` derives a bounded torso lean from changes in horizontal velocity. Acceleration produces a subtle forward weight shift; braking produces a counter-lean as momentum is shed. The response is smoothed independently from locomotion physics and covered by the headless smoke test.
