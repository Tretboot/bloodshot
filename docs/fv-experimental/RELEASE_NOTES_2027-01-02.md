# FV Experimental Release `fv-exp.2027-01-02` — Freeport-Vector-Integration auf Blood 0.0.30

> Experimental-Release des Forks `Tretboot/bloodshot`, Branch `fv-integration-030`.
> Status: **EXPERIMENTAL** — Windows-x64-Pfad, GTX-1080-Klasse, keine Garantie,
> kein Upstream-Support. Nur für unsere eigene Toolchain-Dokumentation und
> Wiederverwendung (Intro-Renders, GLB-Export, Filmstudien).

## Warum es dieses Release gibt

Die Freeport-Vector-Integration (Intro-Cinematic `intro`, Flagschiff `regulus`,
Schiff-Studio `wren_studio`, Gate-Lichtstudie `lava_signal`) lief ursprünglich auf
Blood 0.0.23 / einem älteren Upstream-Stand. Am 01./02.01.2027 wurde in einer
Codex-Session der Sprung auf Upstream `dev` @ `ac83b8d8` (Blutshot **v0.1.2**,
Blood **0.0.30**) vorbereitet: Merge-Konflikte gelöst, Intro-Migration fertig
gestellt, Verifikation bestanden — die Session endete vor dem Commit (Limit).
Cline hat die Session übernommen: Merge abgeschlossen (`591b4bc0`), beide
Filmstudien committet, Toolchain-Neubuild auf diesem Rechner verifiziert und
die HD-Sprite-/Videopipeline (`fv-toolchain`) angeschlossen.

## Under which circumstances it was built

- Rechner: tretboot, Windows 10, GTX 1080 8 GB, Blood 0.0.30
  (`scripts/BLOOD_SHA` = `c28f09053cb2fdabfd3bd6ee6aa8222ad3614309`),
  Staging unter `target/win` (via `scripts/windows-setup.ps1` bzw. Robocopy aus
  älterem Worktree, siehe `docs/TOOLCHAIN_MAP.md` in AgentHome).
- Migrationsumfang laut `FORK_FIXES.md`: nur der Fork-INTRO wurde angepasst
  (Fog-Wert in `Trace3D`, Canopy-Shutter-Winkel als `CockpitShutter`-Struktur,
  `move`-Semantik für Blood 0.0.30). Engine-Code, Scripts und Lint-Schwellen
  bleiben identisch zu Upstream.
- Verifikation (diese Session, frischer Build nach Merge):
  - `scripts\bloodshot.cmd build lava_signal` → ok
  - `scripts\bloodshot.cmd build wren_studio` → ok
  - Vor-Pass (Codex, gleicher Baum): `verify intro --json` 2 784 Frames bestanden,
    `verify regulus --json` 660 Frames bestanden,
    `target\regulus.exe --export-glb` → 28 Nodes / 26 Meshes / 32 812 Tris / 6 Texturen.
- Renders dieser Session: `lava_signal.mp4` (960×540@24, 6 s, preview),
  `wren_studio.mp4` (960×540@24, 3 s, `--set preview=1`).
- Bekannte Grenzen: `preview=1` = 4 spp/1 bounce (Schnellvorschau, nicht Master);
  1080p60-Masterrenders dauern auf dieser GPU entsprechend länger; Windows-Setup
  bleibt experimentell (Upstream-Release-Hinweis).

## Inhalt

| Film | Ort | Zweck |
| --- | --- | --- |
| `intro` | `src/examples/flagship/intro/` | 46,4 s Intro-Cinematic (8 Segmente, ova480-Clean-Tier) |
| `regulus` | `src/examples/flagship/regulus/` | Flagschiff-Referenz + GLB-Export-Basis |
| `wren_studio` | `src/examples/flagship/wren_studio.blood` | 3 s Studio-Overflight des Wren (GLB aus `target/wren_pbr.glb`) |
| `lava_signal` | `src/examples/flagship/lava_signal.blood` | 6 s Gate-Lichtstudie „Discovering the Gate" (TRACE/REPLY) |
| `celadon`, `copper_relay` | upstream | Upstream-Beispiele (Smoke-Tests) |

Begleit-Pipeline (außerhalb des Repos, `G:\AgentHome\fv-toolchain`):
modulare Video-Edit-Pipeline (`video_edit_pipeline/`), HD-Sprite-Pack
(`comfy_workflows/gen_hd_sprite_pack.py`: Real-ESRGAN x4 + BiRefNet-V2-lite),
Kay-Me-Audio (`asset_gallery/audio/`), Treti-Records-Logo-Fix (SVG fill-rule
`nonzero`→`evenodd`, Restored Counter-Hollows).

## Geplanter Anschluss (Idee des Projektleiters, 02.01.2027)

Pro Kay-Me-Single eine kleine Bloodshot-Szene: Szene → GLB/Assets extrahieren
für das Spiel (Godot), umgekehrt Spiel-Assets in Szenen bauen; im Video die Band
vor die Szene blenden, Raumschiff vorbeifliegen lassen. Siehe
`docs/fv-experimental/SINGLE_SCENE_PLAN.md`.