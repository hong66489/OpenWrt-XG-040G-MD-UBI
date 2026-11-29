#!/usr/bin/env bash
set -euo pipefail

file=${1:?Usage: check-config.sh OPENWRT_CONFIG}
grep -Fxq 'CONFIG_TARGET_airoha_an7581_DEVICE_nokia_xg-040g-md-ubi=y' "$file"
for package in luci luci-ssl luci-theme-argon luci-app-argon-config luci-app-homeproxy     luci-app-passwall luci-app-openclash luci-i18n-base-zh-cn sing-box xray-core     dnsmasq-full firewall4 nftables-json block-mount fitblk; do
    grep -Fxq "CONFIG_PACKAGE_$package=y" "$file" || {
        printf 'Required built-in package missing: %s\n' "$package" >&2
        exit 1
    }
done
printf 'Official UBI target and required user packages are built in.\n'

here=$(cd "$(dirname "$0")/.." && pwd)
while IFS= read -r option; do
    if ! grep -Fxq "$option" "$file"; then
        printf 'Upstream defconfig did not retain: %s\n' "$option"
    fi
done < <(grep '^CONFIG_.*=y$' "$here/config/nokia_xg-040g-md-ubi.config")
