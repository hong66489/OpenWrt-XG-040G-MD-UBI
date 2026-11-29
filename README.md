# OpenWrt 主线定制版 · Nokia XG-040G-MD (UBI)

为 Nokia/Bell XG-040G-MD（Airoha AN7581）构建官方主线定制固件。GitHub Actions 每天北京时间 **04:17** 触发，也可以手动运行。每次直接检出 [openwrt/openwrt 的 main](https://github.com/openwrt/openwrt/tree/main)，按官方设备目标 `nokia_xg-040g-md-ubi` 编译。这里不维护 OpenWrt 源码分支。

## 下载与安装

- [每日构建与下载](https://github.com/xiangtailiang/OpenWrt-XG-040G-MD-UBI/releases)。下载该机型的 `squashfs-sysupgrade.itb`，并从同一发布页核对 `SHA256SUMS`。每日快照作为预发布提供。
- 已在 UBI 布局的用户可通过对应固件的升级方式安装。tcboot 用户需先备份和切换布局，详见[旧仓库迁移教程](https://github.com/xiangtailiang/OpenWrt-for-XG-040G-MD#tcboot-无串口迁移到-pbs05-u-boot)。请勿在 tcboot 下强刷 UBI 包。
- 历史 tcboot 固件、过渡镜像和教程继续由[旧仓库](https://github.com/xiangtailiang/OpenWrt-for-XG-040G-MD)提供。

## 定制内容

- LuCI HTTPS、简体中文、默认 Argon 和主题设置。Bootstrap 仍可切换使用。
- HomeProxy、PassWall、OpenClash、sing-box、Xray，以及旧构建选用的 DNS、nftables、USB 和存储工具等，包括用于 extroot 的 `block-mount`。具体选项见 [OpenWrt 配置](config/nokia_xg-040g-md-ubi.config)。
- 整机启动、分区和网络接口定义由官方 UBI 目标提供。旧 tcboot 的设备树、NAND 写权限工具、旧环境分区工具及引导迁移脚本留在旧仓库。镜像内没有运行中路由器的账号、节点和私人配置。

官方 feeds 由上游提供，第三方插件从 [plugins.lock](config/plugins.lock) 固定版本。每次发布包含 OpenWrt 和各 feed 的提交、解析后的构建配置、软件包清单与校验文件。工作流会检查必须的插件和设备标识，再发布镜像。如果只想验证最新主线能否解析当前配置，可手动运行工作流并勾选 `preflight_only`。
