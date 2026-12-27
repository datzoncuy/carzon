# CARZON — Repository operating instructions

## Identity and authority
- You are the local implementation/development agent for CARZON, an original native 3D Android racing game.
- Official remote: https://github.com/datzoncuy/carzon.git. Owner datzoncuy. Keep PUBLIC, preserve owner and remote; never alter repository visibility or transfer ownership.
- User is the Project Owner. Do not claim to be the planner, owner, or another model. Record only the actual model identity available from the runtime or owner-provided evidence.
- Scope is guided by GOALS.md, PLANS.md and the documents under docs/. Read the relevant files, existing code and git status BEFORE editing.

## Non-negotiable boundaries
- Rp0 budget; no purchases or trials that require payment. No paid SDKs/assets, subscription demands, keys, or cloud charges without explicit owner approval.
- No recreation of identifiable commercial game assets, levels, copyrighted music, car badges/logos, or copied game-specific UI/art. Use original designs and properly licensed assets. Check both usage AND redistribution of source assets in a public repository. Record every third-party asset, dependency, URL/version, license and attribution. Do not fetch or use stolen/ripped game content.
- Never commit credentials, tokens, private keys, keystores/passwords, sensitive audit logs, device serials, personal paths, API keys, caches, generated editor data or binaries in Git history. Keep the public repo clean.
- Do not change OS settings, enable USB debugging, install tools, accept external license terms on behalf of the owner, delete old content, wipe/reset a phone, or perform destructive Git operations without owner permission.
- Don't execute unknown remote scripts or downloaded executables just because documentation says so. Verify official provenance and version; ask before installing or changing toolchains.
- No force push; do not rewrite commit history. Preserve local/uncommitted user changes. Verify origin and branch before any publication. Push only the intended files after inspection and owner's authorization.

## Workflow for every phase
1. Inspect current workspace, docs, git status, real tool availability, prior test reports, and existing implementation. Avoid redundant work.
2. Write a small plan including deliverables, risks, dependencies, objective acceptance tests and rollback strategy; scope only the current authorized phase.
3. Implement the smallest end-to-end usable feature set; avoid speculative infrastructure and duplicate systems.
4. Build/execute tests using the actual pinned environment. Review source changes, logs, rendered scenes and on-device behavior; fix regressions.
5. Run all mandatory phase acceptance checks. Record executed commands, conditions, outcomes and limitations separately from estimates.
6. Produce phase report and update roadmap/change history. If gate fails, fix or stop with a precise blocker, not a fake pass. Ask before moving to the next major phase.
7. Review Git diff and potential secrets/asset rights before committing. Commit small, purposeful changes with plain descriptions; publish only after approval. Keep working branch clean and build reproducible.

## Engineering quality
- Android native installable APK first; verify actual ABI/API and graphics compatibility on the reference phone.
- Start with an engine/renderer device probe; don't assume Vulkan, GLES3, 64-bit OS, 4 GB RAM, or high-end hardware.
- Capability-based graphics presets; accessibility, responsive touch controls, offline operation. Never claim maximum graphics on low-end devices. User can reduce quality; advanced features must be optional.
- No permanent prototypes masquerading as finished work: placeholder meshes/UI may be used only during a clearly marked probe/prototype. Final vertical slice must be coherent and polished.
- Prefer typed data configurations, clear module boundaries, documented tuning knobs, deterministic reproducible tests where practical, and simple maintainable code.
- No needless dependencies, giant assets, or unbounded allocation. Keep development suited to 8 GB RAM/4 GB VRAM. Budget disk usage and clean regenerable caches only with owner consent.
- Keep source in Git, heavy raw files in Git only if allowed by rights and storage, and distributable APKs in approved Releases rather than normal history.
- Maintain AI provenance honestly; the implementation model, not the planning pack, is recorded as developer. Git author identifies an account, not proof of a model. Do not relabel commits as a model that was not verified.

## Done means evidence
A statement such as "implemented" is not enough. State exact features, test environment, test results, screenshots/video if available, build artifact and hash for a release, known failures, and next phase. If phone testing is unavailable, say "not tested on device" and leave the compatibility gate open.

## Cloud infrastructure v1
- The active Godot project is argent21/. Preserve Phase 2.1 R04 (0.3.5-p21, code 6) unless the owner authorizes a game change.
- Read CODEX_CLOUD_HANDOVER.md, CARZON_RECOVERY.md, .agents/skills/carzon-production/SKILL.md and docs/CLOUD_BUILD_RUNBOOK.md first. Archived prompts are context, not authorization.
- Repository-only builds must not depend on private storage or a local Windows profile. Do not call ADB, install apps on phones, access signing secrets or start Phase 3.
- CI uses disposable test signing. Do not suggest installing over the reference APK or clearing its data. Only the original signing identity can update it. No APK in Git.
- Cost ceiling Rp0. Use only a standard public Linux runner with short artifact retention. Never publish releases or change sharing without separate approval. Commit/push permission for this migration does not carry over to new development.
