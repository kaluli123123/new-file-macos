#!/bin/bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
arch=$(/usr/bin/uname -m)
case "$arch" in
    arm64) rust_arch=aarch64 ;;
    x86_64) rust_arch=x86_64 ;;
    *) echo "不支持的 Mac 架构：$arch" >&2; exit 1 ;;
esac
rust_target="$rust_arch-apple-darwin"
export MACOSX_DEPLOYMENT_TARGET=14.0
cargo build --manifest-path "$root/Cargo.toml" --target "$rust_target" \
    --target-dir "$root/target" --release --offline

mkdir -p "$root/dist"
stage=$(mktemp -d "$root/dist/.build.XXXXXX")
trap 'rm -rf "$stage"' EXIT
name='Finder New File.app'
app="$stage/$name"
extension="$app/Contents/PlugIns/FinderNewFile.appex"
mkdir -p "$app/Contents/MacOS" "$extension/Contents/MacOS"
cp "$root/macos/Host-Info.plist" "$app/Contents/Info.plist"
mkdir -p "$app/Contents/Resources"
cp -R "$root/macos/Resources/zh-Hans.lproj" "$app/Contents/Resources/"
cp "$root/macos/FinderSync-Info.plist" "$extension/Contents/Info.plist"

xcrun swiftc -target "$arch-apple-macos14.0" -parse-as-library -Osize -warnings-as-errors \
    -import-objc-header "$root/macos/NewFileCore.h" \
    "$root/macos/Host.swift" "$root/macos/HandoffRequest.swift" \
    "$root/macos/WriteTarget.swift" "$root/macos/NewFileDialog.swift" \
    "$root/target/$rust_target/release/libfinder_new_file.a" -framework Security \
    -o "$app/Contents/MacOS/FinderNewFile"
xcrun swiftc -target "$arch-apple-macos14.0" -parse-as-library -Osize -warnings-as-errors \
    -module-name NewFileFinder -application-extension \
    "$root/macos/FinderSync.swift" "$root/macos/HandoffRequest.swift" \
    -framework Foundation -Xlinker -e -Xlinker _NSExtensionMain -Xlinker -dead_strip \
    -o "$extension/Contents/MacOS/FinderNewFileExtension"

/usr/bin/codesign --force --sign - --entitlements "$root/macos/FinderSync.entitlements" "$extension"
/usr/bin/codesign --force --sign - "$app"
/usr/bin/codesign --verify --deep --strict "$app"

destination="$root/dist/$name"
if [[ -e "$destination" || -L "$destination" ]]; then
    if [[ -L "$destination" ]] || [[ $(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' \
        "$destination/Contents/Info.plist") != local.findernewfile.app ]]; then
        printf '不覆盖已有路径：%s\n' "$destination" >&2
        exit 1
    fi
    mv "$destination" "$stage/previous.app"
fi
if ! mv "$app" "$destination"; then
    if [[ -d "$stage/previous.app" ]]; then mv "$stage/previous.app" "$destination"; fi
    exit 1
fi
printf '%s\n' "$destination"
