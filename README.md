<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/brand/bloodshot-dark.svg">
    <img alt="Bloodshot" src="docs/brand/bloodshot-light.svg" width="400">
  </picture>

**A code-first film studio written in [Blood](https://github.com/anomalyco/blood).**

[Install](#install) · [Example films](docs/films.md) · [Make a film](skills/bloodshot/references/first-film.md) · [Docs](docs/)

</div>

> [!WARNING]
> **Bloodshot is early (`0.1.0`) and will change a lot, with no backward compatibility before `1.0`.**
> It targets Blood `0.0.30`.

> [!NOTE]
> **This is the [Tretboot](https://github.com/Tretboot/bloodshot) fork of
> [anomalyco/bloodshot](https://github.com/anomalyco/bloodshot)** — synced with
> upstream `dev` and extended so Windows x64 builds work out of the box on older
> x86-64 CPUs **without AVX/AVX2** (verified end-to-end on an Intel Xeon X5670 +
> NVIDIA GTX 1080, Windows 10 build 19045), where upstream's `-march=x86-64-v3`
> default crashes every generated binary with `0xC000001D`.
> [Fork showcase: FV Regulus-1](#fork-showcase-fv-regulus-1--wren) ·
> [What changed in this fork](FORK_FIXES.md) ·
> [Windows & older-hardware quick start](#older-x86-64-hardware-no-avxavx2).
> AVX2 (`x86-64-v3`) machines keep the upstream default untouched. Only Windows
> x64 has been tested on legacy CPUs (the official Linux `blood` compiler binary
> itself requires `x86-64-v3`; see [Setup](docs/setup.md#linux-headless)).

## Fork showcase: FV Regulus-1 & Wren

Built and path-traced entirely in Blood ([`src/examples/flagship/regulus/`](src/examples/flagship/regulus/main.blood))
on a **2010 Intel Xeon X5670 (no AVX/AVX2)** + **NVIDIA GeForce GTX 1080 (Vulkan `wgpu`)**
using this fork's automatic `BLOOD_CPU=generic` pipeline — 4 shots (11 s @ 60 fps, 660 frames,
CPU-verified `CLEAN`, BS.1770-4 mastered audio, and binary glTF 2.0 export for Godot):

| Hangar Pad Liftoff & Pivot | Overhead Volumetric Light & Truss Shadows | Neon Airlock & Colored Thruster Mist |
| :---: | :---: | :---: |
| ![FV Regulus-1 parked on hangar pad with docked Wren](docs/images/regulus-01-pad.png) | ![FV Regulus-1 flying through overhead warm amber and cool white light shafts](docs/images/regulus-02-hangar-lights.png) | ![FV Regulus-1 punching through the magenta and cyan airlock with colored thruster mist](docs/images/regulus-03-airlock-mist.png) |

| Colossal Orbital Station Scale Reveal | Hero Engines & Wren Dorsal Undocking | Crescent Planet Flyby & Split Formation |
| :---: | :---: | :---: |
| ![Tiny FV Regulus-1 emerging from the glowing hangar slot of a colossal space station](docs/images/regulus-04-station-scale.png) | ![Close rear view of FV Regulus-1 De Laval bells as mini-fighter Wren lifts off](docs/images/regulus-05-wren-undock.png) | ![FV Regulus-1 and Wren splitting past a curl-warped crescent planet against pure-black stars](docs/images/regulus-06-planet-split.png) |

```powershell
# Verify all 660 frames on CPU, render stills, export GLB, or render full MP4 with audio
.\scripts\bloodshot.cmd verify regulus
.\scripts\bloodshot.cmd frame regulus f215 target\regulus_hangar.png
.\scripts\bloodshot.cmd render regulus target\regulus.mp4 --backend nvenc

# Export static FV Regulus-1 + Wren hero geometry as GLB (28 named nodes, 6 PBR textures)
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
. .\target\win\env.ps1
.\target\regulus.exe --export-glb target\fv_regulus_1.glb --at f0
```

> Upstream's `celadon` and `copper_relay` starter films remain intact under `src/examples/flagship/`.

Write a film in code instead of clicking through five different apps. Bloodshot
combines 3D modeling, path tracing, simulation, 2D motion graphics, compositing,
editing, and sound mixing in one codebase. Each film compiles to a single ~5 MB
native binary (system frameworks only on macOS, with optional OIDN; `wgpu-native`,
FFmpeg, and system media/font libraries on Linux and Windows), and every frame renders
independently with deterministic output — so you can preview, verify, or split
any frame across machines in any order and get the same pixels and audio.

- **3D modeling & textures.** Build meshes in code with lathes, sweeps, lofts, splines,
  subdivision, and parallel sparse SDF sculpting and booleans (up to `1024³`). Bake 16-bit
  procedural PBR textures and HDR environments directly in Blood, or import and export glTF/GLB.
- **Path tracing & shading.** Hardware-accelerated MetalRT on Apple Silicon (plus headless
  Linux CPU/WGSL) with OpenPBR materials, dispersion, subsurface scattering, wetness, hair
  fibers, physical cameras (depth of field and shutter motion blur), AgX/OCIO film-stock
  grading, and optional Open Image Denoise.
- **Simulation & FX.** Fluids, splashes, shallow water and wet films, fire and smoke plumes,
  cloth, soft and rigid bodies, fracture, hair grooming and dynamics, procedural trees and
  foliage, particles, electrical arcs, and character rigging with lip-sync visemes.
- **2D motion & compositing.** Kinetic typography, isolated layers, masks, mattes,
  planar and point tracking, custom GPU shaders, and linear EXR plates.
- **Editing & delivery.** Multi-track timeline and `project` CLI with cuts, speed ramps,
  LUTs, and H.264, HEVC, ProRes, and EXR export.
- **Sound & mastering.** Keep picture and sound on one beat grid. Synthesize foley and music,
  trigger sample kits, duck music under dialogue, and master to a BS.1770-4 loudness target.
- **Built for fast iteration and agents.** Check every frame on the CPU in milliseconds for
  clipping, overlaps, and pops before rendering. Inspect any pixel with `--pick`, search the
  API with `catalog`, measure renders with `measure` and `qa`, and adjust typed parameters
  with `--set` without recompiling.

## Install

Bloodshot ships standalone CLI builds for **macOS arm64** and **Linux x86_64** from
[Anomaly Releases](https://anoma.ly/release/bloodshot/cli/stable.json). Pick whichever
install method fits your machine.

### Install script

Works on macOS arm64 and Linux x86_64:

```sh
curl -fsSL https://anoma.ly/release/bloodshot/cli/stable/install | sh
```

The installer verifies the macOS code signature or the Linux ed25519 signature, installs
`bloodshot` to `~/.local/bin`, and writes an `install.json` receipt. Use
`BLOODSHOT_INSTALL_CHANNEL=dev` for the dev channel or `BLOODSHOT_INSTALL_DIR` to change
the install directory. `bloodshot update` updates direct installs from the channel they
were installed from.

### Homebrew

macOS (Apple Silicon) and Linux x86_64:

```sh
brew install anomalyco/tap/bloodshot
```

Upgrade with `brew upgrade anomalyco/tap/bloodshot`.

### Arch Linux (AUR)

```sh
yay -S bloodshot-bin
```

Or use any other AUR helper; the package is `bloodshot-bin`.

### Build from source

For development, custom builds, or Windows x64 (experimental):

- **macOS 15+ with Apple Silicon:** install the latest Xcode Command Line Tools.
- **Linux x86_64:** install the packages listed in [Setup](docs/setup.md#linux-headless).
- **Windows x64:** see the experimental [Windows setup](docs/setup.md#windows-x64-headless).
  On a CPU without AVX (roughly any Intel or AMD chip before ~2013), also read
  [Older x86-64 hardware (no AVX/AVX2)](#older-x86-64-hardware-no-avxavx2).

Then run:

```sh
./scripts/bloodshot setup
./scripts/bloodshot build celadon
./target/celadon --still target/cup.png --at f57
```

This builds [Celadon](src/examples/flagship/celadon.blood) — a 193-line 3D path-traced
study of a turned ceramic cup with depth of field, live `--set` parameters, and GLB
export — and renders a single 1080p frame to `target/cup.png`. Run
`./scripts/bloodshot render celadon` for the full 2-second 1080p60 film, or
`./scripts/bloodshot render copper_relay` for a minimal 2.5-second 2D-and-audio starter
([Copper Relay](src/examples/flagship/copper_relay.blood)). See the
[first-film guide](skills/bloodshot/references/first-film.md) to write your own.

[Setup](docs/setup.md) installs the pinned Blood toolchain ([scripts/BLOOD_SHA](scripts/BLOOD_SHA))
locally via [install-toolchain.sh](scripts/install-toolchain.sh) for `macos-arm64`,
`linux-x86_64`, and `linux-arm64`. To build the standalone CLI locally, see the
[standalone CLI section](docs/setup.md#standalone-cli-macos-arm64-and-linux-x86_64).

### Older x86-64 hardware (no AVX/AVX2)

By default, Blood `0.0.23` emits `-march=x86-64-v3` (AVX2 + FMA + BMI1/2 + F16C
+ MOVBE + LZCNT) for every x86-64 build. On older x86-64 CPUs — pre-Haswell
Intel (Core 2, Nehalem, Westmere Xeon X56xx, Sandy Bridge, Ivy Bridge),
Pentium/Celeron/Atom chips without AVX2, and pre-Excavator AMD — every compiled
film or CLI binary dies immediately at startup with `0xC000001D`
(`STATUS_ILLEGAL_INSTRUCTION`).

Blood `0.0.23` already ships a baseline-compatible `blood.exe` on Windows, and
its official Windows `std-store` contains only ISA-neutral K2 metadata (no
precompiled native archive), so setting `BLOOD_CPU=generic` fixes code
generation completely with **no std-store rebuild and no extra git clone**.

This fork automates that across every Windows entry point:

- `scripts/windows-setup.ps1` probes full `x86-64-v3` CPUID + XCR0 support
  during setup, caches the result in `target/win/.cpu-x86-64-v3`, and writes
  `BLOOD_CPU=generic` (plus `BLOOD_TEST_TIMEOUT_MS=180000`) into
  `target/win/env.ps1` and `target/win/env.sh` on pre-`x86-64-v3` hosts. Pass
  `-BaselineCpu` to opt in on a modern PC as well.
- `scripts/lib/cpu.sh`, `scripts/lib/env.sh`, `scripts/view`,
  `scripts/measure`, and `scripts/package-cli.sh` all apply the same baseline
  policy automatically (honoring `BLOODSHOT_BASELINE_CPU=1` / `--baseline-cpu`
  for portable builds, `BLOODSHOT_BASELINE_CPU=0` to opt out, and always letting
  caller-set `BLOOD_CPU` win).
- `src/linux/trace/scene.c` fixes a Windows `clang 23 -Werror` build failure
  (`-Wunused-but-set-global` on POSIX-only BVH counters).

**Quick start on Windows x64 (including older pre-AVX CPUs):**

Install Git for Windows, [Visual Studio 2022 Build Tools](https://visualstudio.microsoft.com/downloads/)
(*Desktop development with C++* workload, which includes the Windows SDK), and
LLVM 19+ (`winget install LLVM.LLVM`). Then, in PowerShell from the checkout root:

```powershell
# 1. One-time local setup (downloads & SHA-256-verifies Blood, wgpu-native, FFmpeg, zlib;
#    auto-detects pre-x86-64-v3 CPUs and configures BLOOD_CPU=generic automatically)
powershell -ExecutionPolicy Bypass -File scripts\windows-setup.ps1

# 2. Build, verify, render a GPU path-traced still and a full MP4 with audio
.\scripts\bloodshot.cmd verify regulus
.\scripts\bloodshot.cmd frame regulus f215 target\regulus.png
.\scripts\bloodshot.cmd render regulus target\regulus.mp4 --backend nvenc   # NVIDIA NVENC
.\scripts\bloodshot.cmd render regulus target\regulus.mp4                   # software H.264

# 3. Optional: if running target\<film>.exe directly, load target\win\env.ps1 first
#    so target\win\bin (delay-loaded wgpu_native/FFmpeg DLLs) and BLOOD_CPU are set
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
. .\target\win\env.ps1
.\target\regulus.exe --stills target\stills --at f10,f215,f345,f620 --set spp=24
.\target\regulus.exe --export-glb target\fv_regulus_1.glb --at f0
```

To build a portable standalone Windows CLI `.zip` (`bloodshot.exe` + runtime
DLLs) that runs on both older and modern x86-64 CPUs:

```sh
bash scripts/package-cli.sh --target windows-x64 --baseline-cpu --version 0.1.0-local --channel dev --out target/bloodshot-windows-x64.zip
```

**Expected errors and fixes (Windows x64, tested on Windows 10 build 19045):**

| Error / symptom | Cause and fix |
| --- | --- |
| `...cannot be loaded because running scripts is disabled` | Default PowerShell execution policy. Run setup via `powershell -ExecutionPolicy Bypass -File scripts\windows-setup.ps1`, or run `Set-ExecutionPolicy -Scope Process Bypass` before `. .\target\win\env.ps1`. |
| `windows-setup: missing ...tar.exe` or `curl.exe` | Windows 10 1803+ ships both in `System32`; on older or trimmed images enable them in *Optional Features* or install Git for Windows / `winget install curl.curl` and re-run. |
| `windows-setup: clang.exe not found` | Install LLVM 19+ (`winget install LLVM.LLVM`); setup auto-detects `C:\Program Files\LLVM\bin` or honors `BLOOD_CC`. |
| `windows-setup: Visual Studio C++ Build Tools not found` / SDK missing | Install *Visual Studio 2022 Build Tools* with the *Desktop development with C++* workload (includes the Windows 10/11 SDK). |
| SHA-256 mismatch during download | Corrupted or intercepted download — delete the partial archive under `target\win\downloads` and re-run; check proxy/antivirus inspection. |
| Executable exits with `0xC000001D` (`STATUS_ILLEGAL_INSTRUCTION`) | Built without `BLOOD_CPU=generic` on a pre-`x86-64-v3` CPU. Re-run `scripts\windows-setup.ps1` and build via `.\scripts\bloodshot.cmd` (or after `. .\target\win\env.ps1`). |
| `0xC06D007E` when running `target\<film>.exe` directly | Delay-loaded `wgpu_native.dll` / FFmpeg DLLs live in `target\win\bin`. Run via `.\scripts\bloodshot.cmd` or dot-source `. .\target\win\env.ps1` first. |
| `bloodshot check` failures on Windows / older hardware | Expected for macOS-only Metal-comparison GPU tests (`gpu_gfx_tests`, `gpu_cinema_math_tests`). Baseline mode raises `BLOOD_TEST_TIMEOUT_MS` to `180000` (3 min) to avoid false timeouts on slow CPUs. |

**Hardware & tuning notes:**

- **GPU rendering still uses your GPU:** Even on a 2010 CPU, `Scene3D` path
  tracing runs on a Vulkan/D3D12 GPU via `wgpu-native` when supported (verified
  on an NVIDIA GeForce GTX 1080: `BLOODSHOT_GPU_INFO=1` logs `Vulkan NVIDIA
  GeForce GTX 1080`, rendering 1080p 48-spp `celadon` in ~17 s; `--backend nvenc`
  encodes 1080p60 `copper_relay` with 8× shutter blur + 48 kHz AAC at ~6.8 fps).
- **Optional local CPU tuning:** `BLOOD_CPU=generic` targets baseline x86-64
  (SSE2) so binaries work on every 64-bit x86 CPU. On CPUs with SSE4.2 + POPCNT
  (Nehalem, Westmere, Sandy Bridge, Ivy Bridge, Bulldozer) you can optionally
  set `BLOOD_CPU=x86-64-v2` (or `BLOOD_CPU=native`) for local-only builds.
- **Linux note:** `BLOOD_CPU=generic` is platform-neutral at the Blood compiler
  level, but upstream's prebuilt `linux-x86_64` `blood` compiler binary itself
  requires `x86-64-v3` (see [docs/setup.md](docs/setup.md#linux-headless)). Only
  Windows x64 has been verified end-to-end on pre-AVX hardware.
- **AVX2 machines unaffected:** Hosts that pass the `x86-64-v3` probe keep the
  upstream `-march=x86-64-v3` default automatically.

## Model and light in 3D

From [Celadon](src/examples/flagship/celadon.blood), assign an OpenPBR ceramic glaze
to a revolved cup mesh and place it in the scene:

```blood
let clay = bloodshot.Material3D {
    albedo: v(0.219, 0.415, 0.36), roughness: 0.4, base_ior: 1.46
    clearcoat: 0.36, coat_roughness: table.settings.glaze, coat_ior: 1.49
}
s.instance(table.bowl, bloodshot.Transform3D {}, clay)
```

Change a parameter and re-render a still without recompiling:

```sh
./target/celadon --still target/cup.png --at f57 --set glaze=0.4 --set key_width=4.8
```

## Picture and sound on one clock

In [Copper Relay](skills/bloodshot/examples/copper_relay.blood), the same beat triggers
a sound and fades the lamp on over 64 ms:

```blood
fn brightness(t_ns: u64) -> f32 {
    let grid = bloodshot.BeatGrid.new(120.0)
    let contact = grid.beat_ns(3)
    bloodshot.ramp(t_ns, contact, bloodshot.ms(64))
}
```

[Filmmaking guide](skills/bloodshot/SKILL.md) · [Architecture](ARCHITECTURE.md) · [Glossary](docs/GLOSSARY.md) · [Style](docs/style.md) · [Contributing](AGENTS.md)

Bloodshot is [MIT licensed](LICENSE). [Report security issues privately](.github/SECURITY.md).