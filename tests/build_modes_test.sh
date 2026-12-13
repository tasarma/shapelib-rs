#!/usr/bin/env bash
# Build-mode tests for US-001: link the Rust staticlib into shapelib with SHAPELIB_RUST=ON.
#
# Black-box tests at the build seam: configure, build and test the C library in
# throwaway build directories, then check what came out. They never touch ./build.
#
#   S1 (AC1) The default build is pure C: it configures, builds and passes ctest
#            without running cargo, rustc or rustup.
#   S2 (AC2) SHAPELIB_RUST=ON links the shapelib-ffi staticlib into libshp:
#            libshp.so exports the marker symbol in Rust mode, and not in the
#            default mode.
#   S3 (AC3) The C tests pass in Rust mode.
#   S4 (AC4) src/main.rs is gone and `cargo build --workspace` still succeeds.
#
# Usage: tests/build_modes_test.sh [--keep]
#   --keep   keep the temporary build directories for inspection.
#
# Linux only: the Rust-backed build is Linux only. Install strace for the
# strongest S1 check: it records every program the default build runs.

set -uo pipefail

# Remove this marker check once the first real C function (from safileio.c)
# moves to Rust, and check that function's symbol instead (see US-001 notes).
readonly MARKER_SYMBOL="shapelib_rust_linked"
readonly RUST_TOOLS_RE='cargo|rustc|rustup'

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)" || exit 1
readonly REPO
cd "${REPO}" || exit 1
# Shared FetchContent cache, so googletest and benchmark download once per machine.
readonly DEPS_CACHE="${REPO}/target/build-modes-deps"

KEEP=0
[[ "${1:-}" == "--keep" ]] && KEEP=1

WORK="$(mktemp -d)" || exit 1
readonly WORK
cleanup() {
  if ((KEEP)); then
    echo "Kept build directories in ${WORK}"
  else
    rm -rf "${WORK}"
  fi
}
trap cleanup EXIT

PASSED=0
FAILED=0
SKIPPED=0
FAILURES=()
readonly SKIP=77

# Print an indented detail line under the current check.
note() {
  echo "        $*" >&2
}

# check NAME CMD...: run CMD; it passes when CMD succeeds, and is skipped when
# CMD returns SKIP. CMD explains its own failures and skips with note.
check() {
  local name="$1" status
  shift
  "$@"
  status=$?
  if ((status == 0)); then
    echo "  PASS  ${name}"
    PASSED=$((PASSED + 1))
  elif ((status == SKIP)); then
    echo "  SKIP  ${name}"
    SKIPPED=$((SKIPPED + 1))
  else
    echo "  FAIL  ${name}"
    FAILED=$((FAILED + 1))
    FAILURES+=("${name}")
  fi
}

# Run a command, logging its output to a file. On failure, show the log's tail.
run_logged() {
  local log="$1"
  shift
  "$@" >"${log}" 2>&1 && return 0
  note "command failed: $*"
  note "last lines of ${log}:"
  tail -n 20 "${log}" | sed 's/^/          /' >&2
  return 1
}

# configure + build + ctest in one build directory. Extra args go to cmake configure.
build_and_test() {
  local dir="$1"
  shift
  mkdir -p "${DEPS_CACHE}"
  run_logged "${dir}.configure.log" cmake -S "${REPO}" -B "${dir}" \
    -DCMAKE_BUILD_TYPE=Debug -DFETCHCONTENT_BASE_DIR="${DEPS_CACHE}" "$@" &&
    run_logged "${dir}.build.log" cmake --build "${dir}" -j &&
    run_logged "${dir}.ctest.log" ctest --test-dir "${dir}" --output-on-failure -E shp_bench
}

# Print the dynamic symbols libshp.so in the build dir defines, one per line.
# Fails, with a reason, when there's no libshp.so or nm can't read it.
dynamic_symbols() {
  local lib="$1/libshp.so" out
  if [[ ! -e "${lib}" ]]; then
    note "no ${lib}: the build failed"
    return 1
  fi
  if ! out="$(nm -D --defined-only "${lib}" 2>&1)"; then
    note "nm failed on ${lib}: ${out}"
    return 1
  fi
  awk '{print $NF}' <<<"${out}"
}

lib_exports() {
  local symbols
  symbols="$(dynamic_symbols "$1")" || return 1
  grep -qx "$2" <<<"${symbols}" && return 0
  note "libshp.so doesn't export $2: the Rust staticlib isn't linked"
  return 1
}

lib_lacks() {
  local symbols
  symbols="$(dynamic_symbols "$1")" || return 1
  grep -qx "$2" <<<"${symbols}" || return 0
  note "libshp.so exports $2: the default build links Rust code"
  return 1
}

file_absent() {
  [[ ! -e "$1" ]] && return 0
  note "$1 exists"
  return 1
}

# --- S1: the default build is pure C ------------------------------------------
#
# Three layers, so a call by absolute path can't slip through:
#   1. PATH shims: cargo, rustc and rustup on PATH fail and log the call. The
#      real toolchain dirs (e.g. ~/.cargo/bin) leave PATH, and CARGO_HOME and
#      RUSTUP_HOME point at empty dirs, so rustup proxies have no toolchain.
#   2. Build-tree scan: the CMake cache and generated build rules mustn't name
#      a path to cargo, rustc or rustup (find_program caches what it finds).
#   3. strace, when installed: no program named cargo, rustc or rustup runs.

# Fills NO_RUST_ENV with env assignments that hide the Rust toolchain.
NO_RUST_ENV=()
make_no_rust_env() {
  local shims="${WORK}/no-rust-shims" tool entry path_out
  mkdir -p "${shims}" "${WORK}/empty-cargo-home" "${WORK}/empty-rustup-home"
  : >"${WORK}/rust-calls.log"
  for tool in cargo rustc rustup; do
    cat >"${shims}/${tool}" <<EOF
#!/usr/bin/env bash
echo "${tool} \$*" >>"${WORK}/rust-calls.log"
exit 1
EOF
    chmod +x "${shims}/${tool}"
  done

  # Drop PATH entries that hold a real cargo or rustup (e.g. ~/.cargo/bin).
  # Keep system dirs that also hold cmake; the shims come first there anyway.
  path_out="${shims}"
  IFS=':' read -ra entries <<<"${PATH}"
  for entry in "${entries[@]}"; do
    if [[ -x "${entry}/cargo" || -x "${entry}/rustup" ]] && [[ ! -x "${entry}/cmake" ]]; then
      continue
    fi
    path_out+=":${entry}"
  done

  NO_RUST_ENV=(
    "PATH=${path_out}"
    "CARGO_HOME=${WORK}/empty-cargo-home"
    "RUSTUP_HOME=${WORK}/empty-rustup-home"
    "REPO=${REPO}"
    "DEPS_CACHE=${DEPS_CACHE}"
  )
}

STRACE="$(command -v strace || true)"
readonly STRACE
readonly EXEC_TRACE="${WORK}/s1-exec"

default_build_passes() {
  local cmd=(env "${NO_RUST_ENV[@]}" bash -c
    "$(declare -f note run_logged build_and_test); build_and_test \"\$1\"" _ "${WORK}/default")
  if [[ -n "${STRACE}" ]]; then
    cmd=("${STRACE}" -f -ff -qq -e trace=execve -e signal=none -o "${EXEC_TRACE}" "${cmd[@]}")
  fi
  "${cmd[@]}"
}

no_rust_calls_via_path() {
  [[ -s "${WORK}/rust-calls.log" ]] || return 0
  note "calls: $(tr '\n' ';' <"${WORK}/rust-calls.log")"
  return 1
}

# Paths to a Rust tool: "/cargo" followed by a quote, space, ";" or line end.
build_tree_names_no_rust_tool() {
  local hits
  hits="$(grep -rIoE --exclude-dir=Testing "[^[:space:]\"';=]*/(${RUST_TOOLS_RE})([[:space:]\"';]|$)" \
    "${WORK}/default" 2>/dev/null | sort -u)"
  [[ -z "${hits}" ]] && return 0
  note "build tree names a Rust tool:"
  sed 's/^/          /' <<<"${hits}" >&2
  return 1
}

no_rust_exec_traced() {
  local hits
  if [[ -z "${STRACE}" ]]; then
    note "strace not installed: calls by absolute path are covered only by the build-tree scan"
    return "${SKIP}"
  fi
  # One trace file per process, so every execve line is whole. "= 0": it ran.
  hits="$(grep -hE "execve\(\"[^\"]*/(${RUST_TOOLS_RE})\", .* = 0$" "${EXEC_TRACE}".* 2>/dev/null)"
  [[ -z "${hits}" ]] && return 0
  note "the default build ran:"
  sed 's/^/          /' <<<"${hits}" >&2
  return 1
}

test_s1_default_build_is_pure_c() {
  make_no_rust_env
  check "S1 default build configures, builds and passes ctest without cargo" default_build_passes
  check "S1 default build calls no cargo, rustc or rustup on PATH" no_rust_calls_via_path
  check "S1 default build tree names no cargo, rustc or rustup" build_tree_names_no_rust_tool
  check "S1 default build runs no cargo, rustc or rustup (strace)" no_rust_exec_traced
}

# --- S2 + S3: Rust mode -------------------------------------------------------

test_s3_rust_mode_passes_c_tests() {
  check "S3 SHAPELIB_RUST=ON configures, builds and passes ctest" \
    build_and_test "${WORK}/rust" -DSHAPELIB_RUST=ON
}

# Reads the build dirs S1 and S3 leave behind, so it runs after both.
test_s2_marker_only_in_rust_mode() {
  check "S2 SHAPELIB_RUST=ON: libshp.so exports ${MARKER_SYMBOL}" \
    lib_exports "${WORK}/rust" "${MARKER_SYMBOL}"
  check "S2 default build: libshp.so doesn't export ${MARKER_SYMBOL}" \
    lib_lacks "${WORK}/default" "${MARKER_SYMBOL}"
}

# --- S4: no stray binary ------------------------------------------------------

test_s4_no_stray_binary() {
  check "S4 src/main.rs doesn't exist" file_absent "${REPO}/src/main.rs"
  check "S4 cargo build --workspace succeeds" \
    run_logged "${WORK}/cargo-workspace.log" cargo build --workspace
}

# --- main ---------------------------------------------------------------------

echo "US-001 build-mode tests (work dir: ${WORK})"
test_s1_default_build_is_pure_c
test_s3_rust_mode_passes_c_tests
test_s2_marker_only_in_rust_mode
test_s4_no_stray_binary

echo
echo "${PASSED} passed, ${FAILED} failed, ${SKIPPED} skipped"
for f in "${FAILURES[@]}"; do
  echo "  - ${f}"
done
((FAILED == 0))
