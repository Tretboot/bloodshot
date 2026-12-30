# Fork fixes — running Bloodshot on Windows x64 and older x86-64 hardware

This fork ([Tretboot/bloodshot](https://github.com/Tretboot/bloodshot)) tracks
upstream [anomalyco/bloodshot](https://github.com/anomalyco/bloodshot) `dev`
and makes Windows x64 builds work seamlessly on older x86-64 CPUs **without
AVX/AVX2** (`x86-64-v3`), while keeping AVX2 machines on the upstream default.

Synced with upstream `anomalyco/bloodshot` `dev` at `373679f` (`#877`).

## Root cause

1. **Hardcoded `x86-64-v3` codegen default:** Blood `0.0.23` emits
   `-O3 -march=x86-64-v3` (AVX2 + FMA + BMI1/2 + F16C + MOVBE + LZCNT) for
   every x86-64 compile unless overridden via `BLOOD_CPU`
   (`compiler/emit/cc/flags.blood`). On pre-Haswell Intel CPUs (such as
   Westmere Xeon X56xx, which lack even AVX1 and XSAVE) and older AMD/Pentium/
   Celeron chips, every generated executable dies immediately at startup with
   `0xC000001D` (`STATUS_ILLEGAL_INSTRUCTION`).
2. **No Windows `std-store` rebuild required:** Blood `0.0.23`'s official
   Windows `blood.exe` already runs on pre-AVX CPUs (fixed upstream in
   `anomalyco/blood#3129`), and Blood `0.0.23` omits precompiled native
   `std-archive` and `dev-runtime` blobs on Windows (`std_archive_supported_target`
   returns `false` for `X86_64Windows`; `k2_std_dev_runtime_at_fd` is Linux-only).
   All 28 files in the official Windows `std-store` are pure ISA-neutral K2
   metadata (verified by comparing SHA-256 hashes byte-for-byte against a local
   `BLOOD_CPU=generic blood build --std-store` rebuild and compiling cold from
   an empty `BLOOD_CACHE_DIR`). Setting `BLOOD_CPU=generic` alone eliminates
   every AVX/FMA/BMI instruction from generated binaries.
3. **Clang 23 `-Werror` porting bug in `src/linux/trace/scene.c`:**
   `bvh_built` and `bvh_reused` were written unconditionally but only read by
   the POSIX-only `bloodshot_trace_bvh_stats`, failing Windows C23 builds under
   `-Wunused-but-set-global -Werror`.

## What changed in this fork

- **`scripts/lib/cpu.sh`** (new) — probes full `x86-64-v3` support via CPUID +
  XCR0 (`_xgetbv(0)` for OS XMM/YMM state save plus SSE3..SSE4.2, POPCNT, CX16,
  MOVBE, AVX, F16C, FMA, AVX2, BMI1, BMI2, LZCNT; Linux reads `/proc/cpuinfo`),
  caches `yes`/`no` in `target/win/.cpu-x86-64-v3`, and exports
  `bs_apply_baseline_cpu` (`BLOOD_CPU=generic`, `BLOOD_TEST_TIMEOUT_MS=180000`).
  Fails open on unknown; caller-set `BLOOD_CPU` always wins; `BLOODSHOT_BASELINE_CPU=1`
  forces baseline mode on any host and `BLOODSHOT_BASELINE_CPU=0` opts out.
- **`scripts/windows-setup.ps1`** — probes `x86-64-v3` during setup, writes
  `target/win/.cpu-x86-64-v3`, emits baseline-aware `target/win/env.ps1` and
  `target/win/env.sh`, adds `-BaselineCpu`, and improves missing-prerequisite
  error messages (`tar.exe`, `curl.exe`, LLVM `clang.exe`, VS Build Tools).
- **`scripts/lib/env.sh` & `scripts/lib/build.sh`** — conditionally sources
  `cpu.sh` (keeping minimal test fixtures such as `tools/wrapper_dir_tests.blood`
  working on Linux/macOS CI), preserves caller `BLOOD_CPU`, skips probing on
  non-compiling commands (`help`, `list`, `static`, `setup`), and logs baseline
  mode concisely on builds/tests.
- **`scripts/view`, `scripts/measure`, `scripts/package-cli.sh`** — wire the
  same baseline CPU policy into the viewer, measurement CLI, and standalone
  Windows `.zip` packager (adding `--baseline-cpu` to `package-cli.sh`).
- **`src/linux/trace/scene.c`** — guards `bvh_built` / `bvh_reused` declarations
  and increments with `#ifndef _WIN32` so Windows C23 builds pass `-Wall -Wextra -Werror`.
- **`README.md`, `docs/setup.md`, `FORK_FIXES.md`** — documents the Windows
  older-hardware workflow, copy-paste-safe commands, troubleshooting table, and
  verified capabilities.

## Verified on pre-AVX Windows hardware

Hardware: **Intel Xeon X5670** (Westmere-EP, 2010 — CPUID AVX=0, OSXSAVE=0,
AVX2=0, FMA=0, BMI=0), **NVIDIA GeForce GTX 1080**, **Windows 10 build 19045**,
VS 2022 Build Tools (MSVC 14.44, Windows SDK 10.0.26100.0), LLVM Clang 23.1.7.

- **Setup & gates:** `scripts\windows-setup.ps1` (PS 5.1) passes end-to-end
  including CPU probe (`no` → `BLOOD_CPU=generic`) and `DelayImport` check;
  `scripts\bloodshot.cmd static` exits 0 (0 stderr); all 75 `windows.c_sources`
  + `varispeed.c` pass `clang -std=c23 -Wall -Wextra -Werror -fsyntax-only`;
  `scripts\bloodshot.cmd lint --check` passes (lint, 0 Python, 0 lexicon violations).
- **Zero AVX codegen verified:** `llvm-objdump -d` confirms **0**
  VEX/AVX/AVX2/FMA/BMI/LZCNT/MOVBE instructions in compiled binaries.
- **Cold stock `std-store` verified:** compiling `copper_relay` from an empty
  `BLOOD_CACHE_DIR` against the unmodified official `target\win\std-store` +
  `BLOOD_CPU=generic` succeeds and passes `--version`, `--lint` (CLEAN, 150 frames),
  and `--still` PNG render.
- **3D GPU path tracing + 2D + video + audio verified:**
  - `celadon`: builds, `verify` → CLEAN (120 frames), renders 1080p 48-spp
    OpenPBR stills on the **GTX 1080 via Vulkan WGSL** (`BLOODSHOT_GPU_INFO=1`:
    `compute: Vulkan NVIDIA GeForce GTX 1080`, ~17 s/frame) and contact strips.
  - `copper_relay`: builds, `verify` → CLEAN (150 frames), renders 1080p60 MP4
    (H.264 + 48 kHz stereo AAC, 8× shutter blur) with both `--backend ffmpeg`
    (~6.3 fps) and hardware `--backend nvenc` (~6.8 fps).
- **All helper CLIs & standalone bundle verified:** `scripts/view`,
  `scripts/measure`, and `scripts/package-cli.sh --target windows-x64`
  (DelayImport + `System32`-only PATH smoke test) all build and run cleanly.

## Platform status

- **Windows x64 (pre-AVX / pre-AVX2 & AVX2):** Verified end-to-end on Windows 10
  build 19045 (Xeon X5670 + GTX 1080). AVX2 hosts keep `-march=x86-64-v3`.
- **Linux x86-64:** `BLOOD_CPU=generic` is platform-neutral in Blood itself,
  and `scripts/lib/cpu.sh` reads `/proc/cpuinfo`, but upstream's prebuilt
  `linux-x86_64` `blood` compiler binary requires `x86-64-v3` (see
  `anomalyco/blood#4092` and [docs/setup.md](docs/setup.md#linux-headless)).
  **Not tested on Linux.**

## Quick start (Windows x64)

```powershell
powershell -ExecutionPolicy Bypass -File scripts\windows-setup.ps1
.\scripts\bloodshot.cmd verify copper_relay
.\scripts\bloodshot.cmd frame celadon f57 target\cup.png
.\scripts\bloodshot.cmd render copper_relay target\relay.mp4 --backend nvenc
```

For direct `target\<film>.exe` invocations, load the staged environment first:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
. .\target\win\env.ps1
.\target\celadon.exe --stills target\stills --at f0,f12,f57
```

See the [README older-hardware section](README.md#older-x86-64-hardware-no-avxavx2)
for troubleshooting and optional CPU/GPU knobs.
