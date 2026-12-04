#!/bin/bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
export MACOSX_DEPLOYMENT_TARGET=14.0
cargo build --manifest-path "$root/Cargo.toml" --target-dir "$root/target" --release --offline
xcrun swiftc -parse-as-library -warnings-as-errors -import-objc-header "$root/macos/NewFileCore.h" \
    "$root/macos/HandoffRequest.swift" "$root/macos/WriteTarget.swift" "$root/tests/WriteTargetCheck.swift" \
    "$root/target/release/libfinder_new_file.a" -o "$stage/check"
"$stage/check"
