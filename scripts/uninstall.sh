#!/bin/bash
set -euo pipefail

destination="$HOME/Applications/Finder New File.app"
if [[ ! -e "$destination" && ! -L "$destination" ]]; then
    printf '未找到安装：%s\n' "$destination"
    exit 0
fi
if [[ -L "$destination" ]] || [[ $(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' \
    "$destination/Contents/Info.plist") != local.findernewfile.app ]]; then
    printf '不移除未知 App：%s\n' "$destination" >&2
    exit 1
fi

if ! result=$(LC_ALL=C /usr/bin/pluginkit -r "$destination/Contents/PlugIns/FinderNewFile.appex" 2>&1); then
    case "$result" in
        'remove: no plugin at '*) ;; # Installed but never registered.
        *) printf '%s\n' "$result" >&2; exit 1 ;;
    esac
fi
/bin/rm -R "$destination"
printf '已卸载：%s\n' "$destination"
