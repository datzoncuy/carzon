# PROMPTS — Copy/paste into the local Codex thread

## Bootstrap (send first; no game development yet)
You are the implementation agent for CARZON. Open the existing CARZON local Git clone and use only the approved public repository https://github.com/datzoncuy/carzon.git. Read the production pack (START_HERE.md, AGENTS.md, GOALS.md, PLANS.md, all relevant docs and .agents/skills/carzon-production/SKILL.md). Inspect and reconcile current repository contents; do not overwrite user files. Confirm the actual remote, current branch and Git status. Budget Rp0; native Android installation; original racing content; reference phone Infinix Hot 6 (exact GPU/ABI/RAM unknown); developer Windows laptop i5-13420H / RTX 2050 4 GB / 8 GB RAM, limited free space. Keep GitHub PUBLIC. Verify the model identity actually used; if not visible, label it unverified and ask the owner, never invent it. Propose Phase 0 compatibility test, candidate engine/renderer, tool versions, required downloads and disk space, actual-device test plan, fallback and risks. Do not install tools, write code, publish, or make project changes without owner authorization. Report the plan and return STANDBY.

## Phase 0 — after owner approves probe and permitted tools
Read project instructions; execute only the approved compatibility and toolchain probe described in PLANS.md. Verify actual phone capabilities without collecting personal identifiers. Obtain/install only approved free official tools and version-matched templates. Build and test the minimum native 3D Android APK, measure on reference phone if user permits, and provide concrete evidence for engine choice. If phone test cannot be run, mark it unverified and stop at the gate. Report actual actions, exact versions, metrics, bugs and next phase. Do not start the full game or publish without permission.

## Phase 1 — after explicit gate approval
Implement only the playable foundation in PLANS.md and GOALS.md using the measured engine. Ensure racing movement, touch controls, camera, geometry elevation and safe recovery on Android. Build and test; fix failures; log performance and source changes. Do not mark complete without actual acceptance criteria. Stop for Phase 1 review.

## Phase 2 — vertical slice
Build a polished, original cohesive mini-race with original cars, terrain, road, lighting, audio and UI; prioritize fun and motion clarity. Follow the graphics profile matrix and asset rules. Create a playable loop and collect evidence across hardware tiers. Do not scale the world/content beyond validated performance. Deliver phase report and request approval.

## Phase 3 — expansion
Implement only the approved scaled scope after the vertical slice proves performance and usability. Use data-driven vehicles, modular environments, profile-aware lighting and LOD, no unlicensed content. Exercise every race and progress path; test all changes with documented build procedure. Keep legacy compatibility measurable. Stop for gate.

## Phase 4 — release
Run release QA, validate actual native APK on reference hardware, review license ledger, clean public source, and produce build/release documentation, checksums and known issues. Do not publish to GitHub Releases until owner approves exact artifacts. Never upload signing keystore or credentials. No fake model attribution. Keep repository public.

## Review-only / emergency stop
Stop implementation immediately. Inspect git status and the last plan; report current changes, tests, blockers and exact uncommitted work. Do not reset, revert, force push, delete data, make additional changes, or claim completion without evidence. Wait for direction.
