# PROJECT ZERO — Master Development Directive

This document records the project's approved autonomous development scope and acceptance standards.

## Product objective

Build an original, complete cinematic 2.5D puzzle-platformer. INSIDE is a quality reference for atmosphere, cinematic framing, physicality, animation, and environmental storytelling only. Do not reproduce proprietary characters, assets, levels, puzzles, compositions, or audio.

A prototype or architecture-only milestone is not a finished product. The release target is a complete, playable Windows game with cohesive art direction, reliable gameplay, original audio, progression, automated validation, and a packaged build.

## Authorized execution

The development agent is authorized to make ordinary reversible technical decisions independently; design and implement systems; refactor existing code; fix defects; add and run automated tests; maintain documentation; and commit incremental changes directly to `main`.

Ask the user only when a task requires unavailable access, a purchase or license, an irreversible action, or a major story/art decision outside the delegated scope. Do not ask for routine technical approval.

## Technical baseline

- Engine: Godot 4.7.2 stable
- Scripting: GDScript
- Target OS: Windows 10
- Renderer: Compatibility / OpenGL 3.3
- Target GPU: Intel UHD Graphics 730
- Prefer modular, testable systems with clear ownership of gameplay, physics, presentation, audio, AI, persistence, and chapter lifecycle.
- Avoid unnecessary dependencies and protect performance on the target hardware.

## Quality requirements

- Character movement must communicate weight, balance, acceleration, deceleration, contact, and environmental response.
- Physics interactions must be stable and predictable.
- Camera composition and cinematic sequences must support player readability and narrative pacing.
- Environments must develop beyond geometric blockouts into cohesive, layered art direction.
- Lighting, atmosphere, particles, weather, and water must be used where they materially support the scene and remain compatible with the target renderer.
- Puzzles, enemy perception and behavior, chapter progression, UI, audio, and persistence must be complete and reusable where appropriate.
- Temporary procedural visuals and synthesized tones may support development, but must not be represented as final production art or sound.
- Prioritize a polished playable vertical slice of Chapter 01 before broadening content across many unfinished chapters.

## Development stages

1. Stabilize project architecture and automated validation.
2. Complete player controls, traversal, and physical response.
3. Improve character animation and visual fidelity.
4. Refine camera behavior and cinematic sequences.
5. Build production-quality environments, lighting, and atmosphere.
6. Complete enemy AI and environmental puzzles.
7. Deliver chapter structure, environmental narrative, and progression.
8. Replace temporary audio with original production sound and music.
9. Complete UI, save/load, and accessibility/reliability details.
10. Test, optimize, and package a Windows release.

Stages may overlap when useful, but new architecture must serve playable content rather than delay it.

## Git and collaboration rules

- Canonical repository: https://github.com/balakhial/project-zero
- Canonical branch: `main`
- GitHub `main` is the source of truth; the user's local checkout is for playtesting.
- Fetch current file contents and blob SHAs before editing existing files.
- Commit small, descriptive, reviewable changes.
- Never force-push, hard-reset, clean, or overwrite uncommitted user work.
- Use tabs for GDScript indentation.
- Preserve Godot `.uid` metadata when applicable.
- Check actual GitHub Actions results after changes and report only verified outcomes.

## Validation and reporting

Headless Godot import/parse and integration smoke tests are necessary but do not establish visual quality, Windows runtime compatibility, input feel, or final gameplay quality. Record these limitations honestly and reserve target-machine playtesting for the user when local hardware/input is required.

Progress reports should be concise and in Persian, covering actual implementation, changed files, verified test results, and the next concrete development focus. Do not present a list of future intentions in place of work that can be performed now.
