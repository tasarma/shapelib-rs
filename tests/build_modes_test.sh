#!/usr/bin/env bash
# Build-mode tests for US-001: link the Rust staticlib into shapelib with SHAPELIB_RUST=ON.
#
# Black-box tests at the build seam: configure, build and test the C library in
# throwaway build directories, then check what came out. They never touch ./build.
#
#   S1 (AC1) The default build is pure C: it configures, builds and passes ctest
#            with no cargo, rustc or rustup reachable.
#   S2 (AC2) SHAPELIB_RUST=ON links the shapelib-ffi staticlib into libshp:
#            libshp.so exports the marker symbol in Rust mode, and not in the
#            default mode.
#   S3 (AC3) The C tests pass in Rust mode.
#   S4 (AC4) src/main.rs is gone and `cargo build --workspace` still succeeds.
#
# Usage: tests/build_modes_test.sh [--keep]
#   --keep   keep the temporary build directories for inspection.
#
# Linux only: the Rust-backed build is Linux only.

set -uo pipefail

# Remove this marker check once the first real C function (from safileio.c)
# moves to Rust, and check that function's symbol instead (see US-001 notes).
readonly MARKER_SYMBOL="shapelib_rust_linked"

readonly REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Shared FetchContent cache, so googletest and benchmark download once per machine.
readonly DEPS_CACHE="${REPO}/target/build-modes-deps"

KEEP=0
[[ "${1:-}" == "--keep" ]] && KEEP=1

WORK="$(mktemp -d)"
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
FAILURES=()

pass() {
  echo "  PASS  $1"
  PASSED=$((PASSED + 1))
}

fail() {
  echo "  FAIL  $1"
  [[ -n "${2:-}" ]] && echo "        $2"
  FAILED=$((FAILED + 1))
  FAILURES+=("$1")
}

# Run a command, logging its output to a file. On failure, show the log's tail.
run_logged() {
  local log="$1"
  shift
  if "$@" >"${log}" 2>&1; then
    return 0
  fi
  echo "        command failed: $*"
  echo "        last lines of ${log}:"
  tail -n 20 "${log}" | sed 's/^/          /'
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

# True when libshp.so in the build dir exports the given dynamic symbol.
exports_symbol() {
  local lib="$1/libshp.so" symbol="$2"
  [[ -e "${lib}" ]] || return 2
  nm -D --defined-only "${lib}" | awk '{print $NF}' | grep -qx "${symbol}"
}

# --- S1: the default build is pure C ------------------------------------------

# An environment where any cargo, rustc or rustup call is recorded and fails.
no_rust_env() {
  local shims="${WORK}/no-rust-shims"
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
  local path_out="${shims}" entry
  IFS=':' read -ra entries <<<"${PATH}"
  for entry in "${entries[@]}"; do
    if [[ -x "${entry}/cargo" || -x "${entry}/rustup" ]] && [[ ! -x "${entry}/cmake" ]]; then
      continue
    fi
    path_out+=":${entry}"
  done

  echo "PATH=${path_out}" "CARGO_HOME=${WORK}/empty-cargo-home" \
    "RUSTUP_HOME=${WORK}/empty-rustup-home"
}

test_s1_default_build_passes_without_cargo() {
  local name="S1 default build configures, builds and passes ctest without cargo"
  # shellcheck disable=SC2046 # word splitting of the env assignments is intended
  if env $(no_rust_env) bash -c "$(declare -f run_logged build_and_test); \
      REPO='${REPO}' DEPS_CACHE='${DEPS_CACHE}' build_and_test '${WORK}/default'"; then
    pass "${name}"
  else
    fail "${name}"
  fi

  name="S1 default build never calls cargo, rustc or rustup"
  if [[ -s "${WORK}/rust-calls.log" ]]; then
    fail "${name}" "calls: $(tr '\n' ';' <"${WORK}/rust-calls.log")"
  else
    pass "${name}"
  fi
}

# --- S2 + S3: Rust mode -------------------------------------------------------

RUST_BUILD_OK=0

test_s3_rust_mode_passes_c_tests() {
  local name="S3 SHAPELIB_RUST=ON configures, builds and passes ctest"
  if build_and_test "${WORK}/rust" -DSHAPELIB_RUST=ON; then
    RUST_BUILD_OK=1
    pass "${name}"
  else
    fail "${name}"
  fi
}

test_s2_rust_mode_links_staticlib() {
  local name="S2 SHAPELIB_RUST=ON: libshp.so exports ${MARKER_SYMBOL}"
  if ((!RUST_BUILD_OK)) && [[ ! -e "${WORK}/rust/libshp.so" ]]; then
    fail "${name}" "no libshp.so: the Rust-mode build failed"
    return
  fi
  if exports_symbol "${WORK}/rust" "${MARKER_SYMBOL}"; then
    pass "${name}"
  else
    fail "${name}" "nm -D --defined-only libshp.so has no ${MARKER_SYMBOL}: the Rust staticlib isn't linked"
  fi
}

test_s2_default_mode_lacks_marker() {
  local name="S2 default build: libshp.so doesn't export ${MARKER_SYMBOL}"
  exports_symbol "${WORK}/default" "${MARKER_SYMBOL}"
  case $? in
    0) fail "${name}" "the default build links Rust code" ;;
    1) pass "${name}" ;;
    *) fail "${name}" "no libshp.so: the default build failed" ;;
  esac
}

# --- S4: no stray binary ------------------------------------------------------

test_s4_no_stray_binary() {
  local name="S4 src/main.rs doesn't exist"
  if [[ -e "${REPO}/src/main.rs" ]]; then
    fail "${name}"
  else
    pass "${name}"
  fi

  name="S4 cargo build --workspace succeeds"
  if (cd "${REPO}" && run_logged "${WORK}/cargo-workspace.log" cargo build --workspace); then
    pass "${name}"
  else
    fail "${name}"
  fi
}

# --- main ---------------------------------------------------------------------

echo "US-001 build-mode tests (work dir: ${WORK})"
test_s1_default_build_passes_without_cargo
test_s3_rust_mode_passes_c_tests
test_s2_rust_mode_links_staticlib
test_s2_default_mode_lacks_marker
test_s4_no_stray_binary

echo
echo "${PASSED} passed, ${FAILED} failed"
for f in "${FAILURES[@]}"; do
  echo "  - ${f}"
done
((FAILED == 0))
