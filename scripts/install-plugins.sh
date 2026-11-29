#!/usr/bin/env bash
set -euo pipefail

here=$(cd "$(dirname "$0")/.." && pwd)
openwrt=$(cd "${1:?Usage: install-plugins.sh OPENWRT_TREE}" && pwd)
test -x "$openwrt/scripts/feeds"
work=$(mktemp -d)
trap 'rm -r "$work"' EXIT
custom="$openwrt/package/custom"
mkdir -p "$custom"

while read -r repo revision; do
    [[ -z "$repo" || "$repo" == \#* ]] && continue
    tree="$work/${repo##*/}"
    git init -q "$tree"
    git -C "$tree" fetch -q --depth 1 "https://github.com/$repo.git" "$revision"
    git -C "$tree" checkout -q --detach FETCH_HEAD
    test "$(git -C "$tree" rev-parse HEAD)" = "$revision"
done < "$here/config/plugins.lock"

install_package() {
    local source=$1 name=$2
    test -f "$source/Makefile"
    # Only remove installed feed symlinks for packages explicitly overridden.
    find "$openwrt/package/feeds" -type l -name "$name" -delete
    test ! -e "$custom/$name"
    mkdir "$custom/$name"
    tar -C "$source" --exclude=.git -cf - . | tar -C "$custom/$name" -xf -
}

install_package "$work/homeproxy" homeproxy
install_package "$work/OpenClash/luci-app-openclash" luci-app-openclash
install_package "$work/luci-theme-argon" luci-theme-argon
install_package "$work/luci-app-argon-config" luci-app-argon-config
install_package "$work/openwrt-passwall/luci-app-passwall" luci-app-passwall

for source in "$work/openwrt-passwall-packages"/*; do
    [[ -f "$source/Makefile" ]] || continue
    install_package "$source" "${source##*/}"
done

# OpenClash uses po2lmo from luci-base during translation compilation.
makefile="$custom/luci-app-openclash/Makefile"
if ! grep -Fq 'luci-base/host' "$makefile"; then
    sed -i '/^include \$(INCLUDE_DIR)\/package\.mk$/i PKG_BUILD_DEPENDS+=luci-base/host' "$makefile"
fi
grep -Fq 'luci-base/host' "$makefile"
