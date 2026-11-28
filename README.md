# PROJECT ZERO

An original 2D cinematic puzzle-platformer prototype built with Godot 4.

## Current milestone — Chapter 01: The Silent Station
- Cinematic station blockout with distant tunnel and signage
- Player movement, jump, idle breathing, and procedural walk/jump poses
- Pushable physics crate
- Pressure plate that opens an animated security shutter
- Patrol guard with directional vision, line-of-sight checks, chase behavior, and caught/retry loop
- Subtle ambient dust particles
- Restart key for quick puzzle retries

## Requirements
- Godot 4.3 or newer (standard build, no .NET required)

## Run
1. Clone or pull this repository.
2. Open Godot and import `project.godot`.
3. Press **F5** to run the project.

## Controls
- **A / D** or **Left / Right**: Move
- **Space** or **W**: Jump
- **R**: Restart the chapter

## First puzzle
Push the metal crate onto the floor pressure plate. The plate opens the security shutter while the crate remains on it. Walk through the opening. A security guard patrols the corridor beyond it: stay out of the guard's line of sight and escape if spotted. Being caught restarts the chapter.

## Project structure
- `scenes/` — Godot scenes
- `scripts/main.gd` — chapter assembly and world composition
- `scripts/player.gd` — player movement and procedural animation
- `scripts/crate.gd` — reusable pushable physics crate
- `scripts/pressure_plate.gd` — reusable weight-sensitive trigger
- `scripts/gate.gd` — animated security shutter
- `assets/` — original art, audio, and fonts (to be added)

## Collaboration
Pull the latest changes with `git pull origin main`. Keep commits small and descriptive.
