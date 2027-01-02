# Fork notes — Tretboot/bloodshot

This fork ([Tretboot/bloodshot](https://github.com/Tretboot/bloodshot)) tracks
upstream [anomalyco/bloodshot](https://github.com/anomalyco/bloodshot) `dev`
and hosts our code-first 3D sci-fi showcase films (`regulus` and `intro`) plus
fork contribution/AI-policy docs (`FORK_CONTRIBUTING.md`, `AI_POLICY.md`).

Integration baseline: upstream `anomalyco/bloodshot` `dev` at `ac83b8d8` and
fork `e34c15a6`. The Blood 0.0.30 migration changes only the fork's intro.
It moves the fog value into Trace3D and groups the canopy's shutter angles.
Engine code, scripts and lint thresholds stay identical to upstream.

## Windows verification for the 0.0.30 migration

Use a fresh staging directory with the matching compiler, std store and pkg.
When running in Git Bash, set TMPDIR to a writable directory outside the
checkout. A cache nested under target fails the isolated DAG builds.

- `scripts\bloodshot.cmd verify intro --json` passed (2,784 frames).
- `scripts\bloodshot.cmd verify regulus --json` passed (660 frames).
- `target\regulus.exe --export-glb target/fv_regulus_030.glb --at f0`
  produced 28 nodes, 26 meshes, 32,812 triangles and six textures.

## Upstreamed fixes (originally pioneered in this fork)

All Windows pre-AVX, delay-load, and `wgpu` lookdev fixes from earlier fork
iterations have now landed upstream in `anomalyco/bloodshot`:

- **`#894` (`bfb26d3`)** — Guard POSIX-only BVH counters in `src/linux/trace/scene.c`
  so Windows Clang 23 `-Wall -Wextra -Werror` builds cleanly.
- **`#1159` (`50b0f12`)** — Automatic `BLOOD_CPU=generic` fallback on Windows x64
  hosts lacking `x86-64-v3` (probes Clang `-march=native` macros + `.cpu` sidecar
  invalidation; no `std-store` rebuild required).
- **`#1110` (`83813db`)** — Keep `TextReveal.KerningSnap` lint-clean at 24, 25,
  and 30 fps (`motion[pop-out]`).
- **`#1111` (`fad78d6`)** — Resolve delay-loaded DLLs from `<exe_dir>\win\bin`
  automatically so direct `.\target\<film>.exe` runs work without `PATH` edits.
- **`#1127` (`fc4f657`)** — Document clear thin glass (`split_glass`), shadow
  shimmer mitigation, and fast direct-light previews on `wgpu`.
- **`#1153` (`7507c4c`)** — Full `wgpu` GPU support for `Scene3D` `MatExt`
  (`Material3D.weather`, masks, weave, microcylinder cloth).

## What this fork adds over upstream `dev`

- **`src/examples/flagship/regulus/`** — 4-shot, 11 s @ 60 fps (`660` frames)
  code-first 3D path-traced showcase featuring **FV Regulus-1** and **Wren**
  (`Air3D` volumetric hangar shafts, `Mist3D` exhaust, orbital station, crescent
  planet, BS.1770-4 mastered audio, `--export-glb`).
- **`src/examples/flagship/intro/`** — 46.4 s @ 60 fps (`2,784` frames)
  FREEPORT VECTOR Director's Cut showcase (original 6-act Amiga ProTracker
  overture + Cinema DSP SFX, `split_glass` polycarbonate canopies, POM armor,
  volumetric bloom lasers, multi-angle HD-2D Nova & Tiny Tinkerer sprites,
  `previz`/`retro90s`/`lookdev`/`hero` render tiers).
- **`FORK_CONTRIBUTING.md`, `AI_POLICY.md`, `README.md`, `FORK_FIXES.md`, `docs/images/regulus-*.png`** —
  fork showcase gallery and transparent human+AI contribution policy.

## Verified on pre-AVX Windows hardware (`bc67988`)

Hardware: **Intel Xeon X5670** (Westmere-EP, 2010 — CPUID AVX=0, OSXSAVE=0,
AVX2=0, FMA=0, BMI=0), **NVIDIA GeForce GTX 1080** (driver `582.78`),
**Windows 10 build 19045**, VS 2022 Build Tools, LLVM Clang 23.1.7.

- `.\scripts\bloodshot.cmd static` → Exit 0 (0 stderr).
- `.\scripts\bloodshot.cmd lint --check` → Exit 0 (0 advice, 0 Python, 0 lexicon).
- `.\scripts\bloodshot.cmd verify regulus` with **`BLOOD_CPU` unset** →
  auto-selected `generic` (`target\regulus.exe.cpu=generic`), `CLEAN (660 frames, 0 findings)`,
  `0` AVX/AVX2/FMA/BMI/LZCNT/MOVBE instructions in `llvm-objdump -d`.
- Direct `.\target\regulus.exe --stills ... --at f0 --set spp=8` **without `target\win\bin` on `PATH`** →
  Exit 0 on GTX 1080 `wgpu` (`denoise=gpu`, `shafts=gpu`).
- `.\scripts\bloodshot.cmd verify intro` (60 fps) & `.\target\intro.exe --lint --fps 24 --json` →
  both `CLEAN` (`0` findings, `audio_qa.passed = true`).

## Quick start (Windows x64)

```powershell
powershell -ExecutionPolicy Bypass -File scripts\windows-setup.ps1
.\scripts\bloodshot.cmd verify regulus
.\target\regulus.exe --stills target\stills --at f10,f215,f345,f620 --set spp=24
.\scripts\bloodshot.cmd render regulus target\regulus.mp4 --backend nvenc
```
