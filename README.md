# CARZON • Harbor Rivals

**Phase 3.2 · Android ARM64 · Godot 3.6.3 · 0.4.2-p32 (10) · pre-release for owner review**

[Download GLES3](https://github.com/datzoncuy/carzon/releases/download/v0.4.2-p32/CARZON-GLES3-arm64.apk) · [GLES2 compatibility build](https://github.com/datzoncuy/carzon/releases/download/v0.4.2-p32/CARZON-GLES2-arm64.apk) · [Checksums and verification](https://github.com/datzoncuy/carzon/releases/tag/v0.4.2-p32)

Race five rivals or explore Port Velora and Lake Argent in Free Drive. Seven cars, per-car customization, four cameras, weather transitions and a 13-scenario offline Performance Lab are included. Device performance and owner approval are pending.

Use GLES3 first. Keep prior QA apps and their data. This is the first install for the stable package IDs. Releases use private owner signing after unsigned CI builds. An update requires the same package, signer and a higher version code.

* [Owner test guide](docs/P32_OWNER.md) · [Cloud report and known issues](docs/P32_REPORT.md) · [Technical guide](docs/P32_TECHNICAL.md)
* [Source project](argent21/project.godot) · [Asset ledger](docs/ASSETS_P32.csv) · [Dependencies](cloud/dependencies.json) · [Production skills v2](.agents/skills/carzon-studio/SKILL.md)
* [Build, signing and release](docs/P32_SIGNING.md) · [Recovery log, newest entry last](CARZON_RECOVERY.md)

## Historical baseline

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

The historic QA workflow used disposable debug certificates. The current workflow produces unsigned builds. Follow the Phase 3.2 signing runbook above.

This project is public for review. The original game content has no blanket redistribution grant. Third-party materials retain their own license terms. Owner review is required before a production release.
