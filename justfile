default: ci

# Same checks as CI
ci: c-test c-test-rust fmt lint test doc deny

c-test:
    cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug
    cmake --build build -j
    ctest --test-dir build --output-on-failure -E shp_bench

c-test-rust:
    cmake -S . -B build-rust -DCMAKE_BUILD_TYPE=Debug -DSHAPELIB_RUST=ON
    cmake --build build-rust -j
    nm -D --defined-only build-rust/libshp.so | grep -qw shapelib_rust_linked
    ctest --test-dir build-rust --output-on-failure -E shp_bench

fmt:
    cargo fmt --all -- --check

lint:
    cargo clippy --workspace --all-targets -- -D warnings

test:
    cargo test --workspace

doc:
    RUSTDOCFLAGS="-D warnings" cargo doc --workspace --no-deps

deny:
    cargo deny check

miri:
    cargo +nightly miri test -p shapelib-core

# US-001: default build stays pure C; SHAPELIB_RUST=ON links the Rust staticlib
build-modes-test:
    tests/build_modes_test.sh

bench-c:
    ctest --test-dir build -R shp_bench -V
