# CARZON

Lake Argent · Godot 3.6.3 Standard · Android ARM64 · **Phase 2.1 / R04 / 0.3.5-p21 (6)**

Original racing vertical slice with Vanta R and Elara GT. The course has seven checkpoints and one finish, a computer opponent, a garage and five quality profiles. The active project is [argent21/project.godot](argent21/project.godot). Start with [CODEX_CLOUD_HANDOVER.md](CODEX_CLOUD_HANDOVER.md).

| Need | Entry |
| --- | --- |
| Infrastructure status | [Migration record](docs/CLOUD_MIGRATION.md) · [Storage audit](CLOUD_STORAGE_AUDIT.md) |
| Build Android | [Build guide](docs/CLOUD_BUILD_RUNBOOK.md) · [Actions](https://github.com/datzoncuy/carzon/actions/workflows/android.yml) |
| Current reference | [Road test](docs/ALPINE_BENCHMARK.md) · [Phase report](docs/PHASE_21_FINAL.md) |
| Dependencies | [Pinned downloads](cloud/dependencies.json) · [Ledger](docs/ASSETS_P21_R04.csv) · [Notices](argent21/licenses/) |
| Recovery | [Checkpoint](CARZON_RECOVERY.md) · [Production skill](.agents/skills/carzon-production/SKILL.md) |

All game assets are included. No Drive mount, paid service, Git LFS, Blender or device connection is needed to load this project. The archived production reports refer to local build outputs that are intentionally outside Git. The owner keeps those archives separately. The original pack's MANIFEST.json describes planning files only. The original AGENTS.md is preserved as docs/AGENTS_PACK_V1.original.md.

For Ubuntu x86-64 with Python 3.11+, curl, Mesa, Xvfb and xauth, use the following in a fresh checkout.

```bash
bash cloud/setup.sh
bash cloud/build.sh --test-only
```

Use the Android workflow for signed test builds. Each CI job generates a new disposable **debug** certificate. It cannot update the production reference in place. Do not uninstall the reference or erase its data. The original signing key must stay outside Git and the artifacts.

This project is public for review. The original game content has no blanket redistribution grant. Third-party materials retain their own license terms. No approval for Phase 3 or public releases is implied.
