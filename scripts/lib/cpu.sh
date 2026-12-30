# shellcheck shell=bash
# x86-64-v3 CPU capability probing and baseline toolchain selection.
# Sourced by scripts/lib/env.sh, scripts/view, scripts/measure, and scripts/package-cli.sh
# after ROOT, WINDOWS and BIN_SUFFIX are set.
#
# Blood 0.0.23 emits `-march=x86-64-v3` (AVX2 + FMA + BMI1/2 + F16C + MOVBE + LZCNT) by
# default on x86-64; on older CPUs every generated binary faults at startup with
# STATUS_ILLEGAL_INSTRUCTION (0xC000001D on Windows). Setting BLOOD_CPU=generic drops
# `-march=` cleanly. On Windows, Blood 0.0.23's official sealed std-store contains only
# ISA-neutral K2 metadata (no precompiled native archive), so BLOOD_CPU=generic alone
# suffices with no std-store rebuild.
#
# Fail-open: when the host cannot be probed, report "unknown" and keep the default
# toolchain rather than downgrading a capable machine.

# Prints "yes", "no", or "unknown" for full x86-64-v3 support.
bs_cpu_has_x86_64_v3() {
  local host cache result="" flags="" req
  if [[ $OSTYPE == linux* ]]; then
    host="$(uname -m 2>/dev/null || echo unknown)"
    [[ "$host" == "x86_64" ]] || { printf 'yes\n'; return 0; }
    [[ -r /proc/cpuinfo ]] || { printf 'unknown\n'; return 0; }
    flags="$(awk -F: '/^flags[[:space:]]*:/ { print $2; exit }' /proc/cpuinfo 2>/dev/null || true)"
    [[ -n "$flags" ]] || { printf 'unknown\n'; return 0; }
    flags=" $flags "
    # Linux /proc/cpuinfo flag names for the x86-64-v3 psABI level
    # (pni = SSE3, cx16 = CMPXCHG16B, abm = LZCNT/POPCNT).
    for req in pni ssse3 sse4_1 sse4_2 popcnt cx16 movbe xsave avx f16c fma avx2 bmi1 bmi2 abm; do
      if [[ "$flags" != *" $req "* ]]; then
        printf 'no\n'
        return 0
      fi
    done
    printf 'yes\n'
    return 0
  fi
  if [[ $WINDOWS != 1 ]]; then
    # macOS arm64 and other non-x86-64 hosts never take the x86-64-v3 default.
    printf 'yes\n'
    return 0
  fi
  cache="$ROOT/target/win/.cpu-x86-64-v3"
  if [[ -f "$cache" ]]; then
    IFS= read -r result < "$cache" 2>/dev/null || result=""
    result="${result%$'\r'}"
    case "$result" in yes|no) printf '%s\n' "$result"; return 0 ;; esac
  fi
  result="$(bs_cpu_probe_x86_64_v3 || true)"
  result="${result%$'\r'}"
  case "$result" in yes|no|unknown) ;; *) result="unknown" ;; esac
  if [[ "$result" == "yes" || "$result" == "no" ]]; then
    mkdir -p "$ROOT/target/win" 2>/dev/null || true
    printf '%s\n' "$result" > "$cache" 2>/dev/null || true
  fi
  printf '%s\n' "$result"
}

# Compiles and runs a baseline C CPUID + XCR0 probe with the staged clang.
# Verifies every x86-64-v3 psABI feature (SSE3..SSE4.2, POPCNT, CX16, MOVBE,
# OSXSAVE + XCR0[XMM|YMM], AVX, F16C, FMA, AVX2, BMI1, BMI2, LZCNT).
# Prints "yes" or "no"; returns non-zero (fail-open) if it cannot compile or run.
bs_cpu_probe_x86_64_v3() {
  local cc="" probe="$ROOT/target/win/cpu-v3check$BIN_SUFFIX" probe_w=""
  if [[ -n "${BLOOD_CC:-}" ]] && command -v "$BLOOD_CC" >/dev/null 2>&1; then
    cc="$BLOOD_CC"
  elif [[ -n "${CC:-}" ]] && command -v "$CC" >/dev/null 2>&1; then
    cc="$CC"
  else
    cc="$(command -v clang 2>/dev/null || true)"
  fi
  [[ -n "$cc" ]] || return 1
  if [[ ! -x "$probe" ]] || [[ "$ROOT/scripts/lib/cpu.sh" -nt "$probe" ]]; then
    mkdir -p "$ROOT/target/win" 2>/dev/null || return 1
    probe_w="$(cygpath -w "$probe" 2>/dev/null || printf '%s' "$probe")"
    LINK="" _LINK_="" "$cc" --target=x86_64-pc-windows-msvc -std=c23 -O1 \
      -fuse-ld=lld -fms-runtime-lib=dll -o "$probe_w" -x c - <<'CPUID_PROBE' 2>/dev/null || return 1
#include <intrin.h>
#include <stdio.h>
int main(void) {
  int r[4] = {0};
  __cpuid(r, 0);
  if ((unsigned)r[0] < 7u) { puts("no"); return 0; }
  __cpuid(r, 1);
  const unsigned need1 =
      (1u << 0) | (1u << 9) | (1u << 12) | (1u << 13) | (1u << 19) |
      (1u << 20) | (1u << 22) | (1u << 23) | (1u << 27) | (1u << 28) |
      (1u << 29);
  if (((unsigned)r[2] & need1) != need1) { puts("no"); return 0; }
  if ((_xgetbv(0) & 0x6ull) != 0x6ull) { puts("no"); return 0; }
  __cpuidex(r, 7, 0);
  const unsigned need7 = (1u << 3) | (1u << 5) | (1u << 8);
  if (((unsigned)r[1] & need7) != need7) { puts("no"); return 0; }
  __cpuid(r, (int)0x80000000u);
  if ((unsigned)r[0] < 0x80000001u) { puts("no"); return 0; }
  __cpuid(r, (int)0x80000001u);
  puts(((unsigned)r[2] & (1u << 5)) ? "yes" : "no");
  return 0;
}
CPUID_PROBE
  fi
  [[ -x "$probe" ]] || return 1
  "$probe" 2>/dev/null || return 1
}

# Applies baseline x86-64 codegen policy when requested (BLOODSHOT_BASELINE_CPU=1)
# or when a Windows host lacks x86-64-v3. Caller-set BLOOD_CPU always wins;
# BLOODSHOT_BASELINE_CPU=0 explicitly opts out.
bs_apply_baseline_cpu() {
  local caller_cpu="${1:-}"
  _BS_BASELINE_CPU_AUTO=0
  if [[ -n "$caller_cpu" ]]; then
    export BLOOD_CPU="$caller_cpu"
    return 0
  fi
  if [[ "${BLOODSHOT_BASELINE_CPU:-}" == "0" ]]; then
    return 0
  fi
  local use_baseline=0
  if [[ "${BLOODSHOT_BASELINE_CPU:-}" == "1" ]]; then
    use_baseline=1
  elif [[ $WINDOWS == 1 ]]; then
    if [[ "${BLOOD_CPU:-}" == "generic" ]]; then
      use_baseline=1
    elif [[ -z "${BLOOD_CPU:-}" && "$(bs_cpu_has_x86_64_v3)" == "no" ]]; then
      use_baseline=1
    fi
  fi
  if [[ $use_baseline == 1 ]]; then
    export BLOOD_CPU="generic"
    export BLOOD_TEST_TIMEOUT_MS="${BLOOD_TEST_TIMEOUT_MS:-180000}"
    _BS_BASELINE_CPU_AUTO=1
  fi
}
