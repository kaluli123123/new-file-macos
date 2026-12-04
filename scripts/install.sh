#!/bin/bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
name='Finder New File.app'
applications="$HOME/Applications"
destination="$applications/$name"
if [[ -e "$destination" || -L "$destination" ]]; then
    printf '不覆盖已有路径：%s\n' "$destination" >&2
    exit 1
fi

/bin/bash "$root/scripts/build.sh"
mkdir -p "$applications"
stage=$(mktemp -d "$applications/.finder-new-file.XXXXXX")
trap 'rm -rf "$stage"' EXIT
/usr/bin/ditto "$root/dist/$name" "$stage/$name"
/bin/mv -n "$stage/$name" "$applications/"
if [[ -e "$stage/$name" ]]; then
    printf '不覆盖已有路径：%s\n' "$destination" >&2
    exit 1
fi
printf '已安装：%s\n请打开该 App，再在系统设置中启用 Finder 扩展。\n' "$destination"
