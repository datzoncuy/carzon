# CARZON — Master Production Pack v1.0
**Tanggal:** 2026-12-26 • **Status:** Plan approved only after owner review; game not started

## Owner handoff
CARZON is an original native 3D racing game for Android. Official repository: https://github.com/datzoncuy/carzon.git. Owner: datzoncuy. Repository **must remain PUBLIC**. Budget Rp0. The local collaborator, as reported by the hardware/connection audit, is datahorizonmodz; its actual Git authorization must be rechecked before push.

This pack is the design and production contract for the local Codex developer. It does NOT contain a game build, imported game assets, or an engine installation. It deliberately does not choose a final engine before the Android compatibility gate.

## Install the production instructions (not the game)
1. Review the entire pack. Extract contents into the root of the existing local CARZON Git clone, not into a second nested repository. Do not replace existing files silently. Do not merge this ZIP itself into the repository.
2. In Codex, open the actual CARZON clone. Provide the text in `PROMPTS.md`, section "Bootstrap". Codex must read `AGENTS.md`, `GOALS.md`, `PLANS.md`, and relevant documents before acting.
3. The first repository changes should be transparent project documentation and tests, if the owner authorizes the commit. No fake authorship, no invented model label, no untested completion claim.
4. Complete **Phase 0: device and toolchain probe** before selecting an engine or implementing a game. No paid asset or unapproved system install.
5. Proceed only through gates. A gate can be rejected, revised, or explicitly approved with named residual risk.

## Key documents
- AGENTS.md — persistent rules for the development agent.
- GOALS.md — product requirements and minimum acceptance.
- PLANS.md — staged roadmap, gates, and stopping conditions.
- PROMPTS.md — copy/paste prompts for each phase.
- docs/GAME_DESIGN.md — experience, scope, vehicle and world concept.
- docs/TECHNICAL_AND_ANDROID.md — architecture, engine decision, mobile compatibility, device tests.
- docs/VISUAL_WORLD_AUDIO.md — art direction, terrain, graphics, sound, optimizations.
- docs/QA_RELEASE.md — reproducible validation, metrics, Android releases.
- docs/ASSET_POLICY.md — Rp0 sourcing, copyright/redistribution, public repo rules.
- docs/AI_DEVELOPMENT.md — truthful provenance records.
- .agents/skills/carzon-production/SKILL.md — repeatable Codex workflow.
- templates/ — decision, device, asset, and phase-report templates.

## Working assumptions requiring validation
- Dev workstation: Acer Nitro V 15 (ANV15-51), i5-13420H, RTX 2050 4 GB, RAM 8 GB, Windows x64; reported free space ~84 GiB C:, ~35 GiB D:. Treat these as constraints, not player requirements. Reserve space for tools and caches; do not publish the full audit.
- Reference Android phone: Infinix Hot 6, exact variant/RAM/GPU/ABI unverified. A legacy configuration can be GLES2-only with very little memory. Do not assume a particular variant or declare support without direct testing.
- Native installed Android APK (not browser, PWA, or WebView game). AAB is an optional future store artifact.
- Proposed game genre: original arcade/simcade driving + racing, offline-first, landscape; Tier Legacy through Ultra on capable hardware.
- Phase scope and targets are a proposal. Owner preferences override the proposed content after agreement; no budget expansion without approval.
