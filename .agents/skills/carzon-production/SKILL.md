---
name: carzon-production
description: Execute CARZON development phases, Android compatibility probes, original asset integration, racing gameplay implementation, performance profiling, QA, and Git publication while enforcing its Rp0 public-repository and evidence-based quality standards.
---

# CARZON production skill

Use for tasks changing or evaluating CARZON code, gameplay, art, audio, Android builds, performance, licensing, releases or project plans. Do not trigger for unrelated projects or general questions. This is a project-specific skill designed to live at the repository root under .agents/skills/carzon-production.

## Procedure
1. Read the applicable AGENTS.md, GOALS.md, PLANS.md and relevant documents. Identify the authorized phase and exact gate. If repo path/remote differs or changes are uncommitted, report and avoid destructive edits.
2. Inspect actual current code, tools, inventory and previous test results. Use local hardware and actual phone facts as constraints; don't infer support from a desktop run. Ask before installations, permissions, spending, USB debugging, public commits or releases.
3. Define work and objective tests before implementing. For a device gate use docs/TECHNICAL_AND_ANDROID.md and templates/DEVICE_TEST.md. For art/audio use docs/VISUAL_WORLD_AUDIO.md and docs/ASSET_POLICY.md. For builds use docs/QA_RELEASE.md.
4. Carry out only authorized work. Use original/rights-cleared source, maintain ledger, and prioritize low-end compatibility and frame-time stability over decorative feature count. Prefer small integrated changes with fallback and tests.
5. Execute relevant tests. Review gameplay visually and on-device when authorized/available; record status accurately. No fake check marks or metrics, no inferred model provenance, no claim of Android support from desktop only.
6. Review Git diff and secret/license risks. Keep owner and PUBLIC visibility unchanged. Prepare commits/push or release only after authorization; do not force push or replace existing files silently.
7. Fill templates/PHASE_REPORT.md and update plan. Note limitations and request approval for next phase. If blocked, stop with a concrete diagnostic and safe options.

## Output quality
Describe what changed, why, reproducible commands, actual test evidence, device/profile, changed files, untested cases, asset clearance and risks. Reference docs/AI_DEVELOPMENT.md for honest model provenance. No fabricated results. No unnecessary dependency or artwork downloads. No paid services.

## Key references
- docs/TECHNICAL_AND_ANDROID.md
- docs/GAME_DESIGN.md
- docs/VISUAL_WORLD_AUDIO.md
- docs/ASSET_POLICY.md
- docs/QA_RELEASE.md
- docs/AI_DEVELOPMENT.md
- templates/PHASE_REPORT.md
- templates/DEVICE_TEST.md
- templates/ASSET_LEDGER.csv
