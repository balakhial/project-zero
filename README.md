# PROJECT ZERO

An original 2D cinematic puzzle-platformer prototype built with Godot 4.

## Current milestone — Chapter 01: The Silent Station
- Data-driven chapter definition resource for chapter identity, world dimensions, spawn/exit points, camera/save bounds, and objective text\n- Cinematic station blockout with distant tunnel and signage
- Player movement, jump, crouch, and procedural movement poses
- Pushable physics crate
- Pressure plate that opens an animated security shutter
- Patrol guard with directional vision, line-of-sight checks, chase behavior, and caught/retry loop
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
- Central GameManager autoload for run state, failure, completion, restart, and progress persistence
- Reusable cinematic director with chapter title cards, animated letterbox bars, and centralized failure/completion overlays
- Chapter presentation is isolated from world assembly so future chapters can reuse the same cinematic layer
- Procedural cinematic lighting: soft overhead light pools, subtle fixture flicker, and a pulsing security-alarm glow
- Lighting responds to generator and auxiliary-circuit state; main and auxiliary zones illuminate independently
- Live chapter HUD reports generator, auxiliary-circuit, and security-shutter states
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
- `resources/chapters/` — reusable chapter definition resources\n- `scripts/chapter_definition.gd` — exported chapter metadata and world configuration\n- `scripts/main.gd` — chapter assembly and world composition
- `scripts/game_manager.gd` — global run state, chapter-aware save validation, noise events, restart flow, and persistent progress
- `scripts/player.gd` — player movement, crouch, pushing, procedural animation, and generic interaction discovery
- `scripts/enemy.gd` — patrol, hearing, investigation, vision, chase, and capture behavior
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


## Traversal improvements
- Buffered jump input and a short coyote-time window make platforming more forgiving.
- The player can remain crouched beneath low ceilings; releasing crouch only restores the standing capsule when three upward clearance checks find enough room.
- Space attempts the ledge-mantle move before a regular jump when appropriate.
- Mantle detection now confirms a vertical ledge face as well as a walkable top surface; an interrupted mantle restores the player's collision shape.


## Low-clearance traversal test
The opening stretch now contains a low overhead beam. Hold **C** (or **S / Down**) to crouch and pass beneath it; release crouch after clearing the beam to stand again. The beam is intentionally placed as a traversal tutorial for the crouch-clearance system.


## Audio prototype
The current audio layer synthesizes short, spatialized impact tones at runtime for footsteps and moving props. It uses no external audio assets yet; dedicated original ambience, footsteps, machinery, and guard sounds remain a later content pass.


## Procedural lighting prototype
Chapter 01 now creates its overhead light pools and security-alarm glow from GradientTexture2D resources at runtime. The lighting director animates restrained fixture variation and an alarm pulse without external texture assets. Final shadow design, fixture-to-power integration, and in-engine visual tuning remain part of the art pass.


### Power-reactive lighting
The first four overhead pools follow main generator power; the remaining four and the red alarm glow follow the auxiliary circuit. Restoring or disabling either system updates its lighting zone through existing device signals, including saved puzzle state on chapter startup.


### Live objective status
The chapter HUD now reads the persisted generator and auxiliary-circuit flags and listens for puzzle and gate state changes. It reports the live generator, auxiliary circuit, and security shutter states instead of leaving the initial objective text unchanged. The shutter exposes a small state signal so UI and future systems can observe it without polling or reaching into its animation internals.


### Security-camera initialization
Security cameras are now created after the station guard, so each camera receives the live guard reference during setup instead of relying on its later fallback lookup. Their power state remains driven by the auxiliary circuit.


## Automated Godot validation

GitHub Actions runs a validation workflow on pushes and pull requests targeting `main`. It installs Godot 4.7.2, imports the project and parses editor-visible resources in headless mode, then launches the main scene for a short headless startup smoke test. This catches many parse, resource-loading, and startup errors before changes are merged; it does not replace visual, input, physics, or full gameplay testing on the target Windows machine.


## Chapter integration smoke test

The CI pipeline now instantiates the main scene and checks the live chapter object graph: player and guard groups, required puzzle devices, generator-to-breaker power propagation, and each configured security camera's guard reference and circuit state. The test runs headlessly with Godot 4.7.2. It validates initialization wiring, not visual presentation or moment-to-moment gameplay.


## Multi-chapter architecture

- `scripts/chapter_catalog.gd` is the central registry for available chapter resources.
- Each `ChapterDefinition` selects its own builder script, so a chapter can use a distinct world composition without changing the main scene.
- Chapter definitions validate their identity, bounds, spawn/exit positions, builder assignment, and next-chapter reference before world assembly.
- `main.gd` resolves a chapter by ID through the catalog and instantiates the builder declared by that resource. Shared systems remain owned by the main scene or GameManager.
- The integration smoke test checks catalog lookup, invalid IDs, definition validation, and the active chapter-to-builder wiring.


## Chapter progression and transition flow

Chapter definitions may declare a `next_chapter_id`. The catalog validates that the target exists before a chapter is loaded. When a chapter is completed, the main scene waits for the completion beat, releases the old chapter builder, and loads the registered next chapter while retaining shared main-scene services and global completion records. An empty next-chapter ID marks the current build's final chapter.


## Shared interaction contract

All player-usable world objects inherit `Interactable` and implement the same typed API: `can_interact(actor)`, `get_interaction_prompt(actor)`, and `interact(actor)`. The player now discovers and invokes interactables through this contract rather than loosely checking method names. New interaction objects should extend `res://scripts/interactable.gd`.
