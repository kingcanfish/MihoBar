<div align="center">

<img src="./docs/public/clashbar-logo.png" width="220" alt="MihoBar Logo" />

# MihoBar

原生 macOS 菜单栏代理客户端，基于 `SwiftUI + AppKit`，由 `mihomo` 驱动。  
采用 macOS 原生 Liquid Glass 与 Apple HIG 交互设计，轻量、稳定，在菜单栏一站式完成配置、节点检索、协议栈查看、规则、连接与系统代理管理。 ✨

<p>
  <img alt="Platform" src="https://img.shields.io/badge/macOS-13%2B-111111?style=flat-square&logo=apple" />
  <img alt="Swift" src="https://img.shields.io/badge/Swift-6.2-F05138?style=flat-square&logo=swift" />
  <img alt="Build" src="https://img.shields.io/badge/Build-SwiftPM-0A84FF?style=flat-square" />
  <img alt="i18n" src="https://img.shields.io/badge/i18n-zh--Hans%20%7C%20en-34C759?style=flat-square" />
  <a href="https://github.com/kingcanfish/MihoBar/releases" target="_blank" rel="noopener noreferrer">
    <img alt="Version" src="https://img.shields.io/github/v/release/kingcanfish/MihoBar?style=flat-square&logo=github" />
  </a>
  <a href="https://github.com/kingcanfish/MihoBar/stargazers" target="_blank" rel="noopener noreferrer">
    <img alt="Stars" src="https://img.shields.io/github/stars/kingcanfish/MihoBar?style=flat-square&logo=github" />
  </a>
  <a href="https://github.com/kingcanfish/MihoBar/issues" target="_blank" rel="noopener noreferrer">
    <img alt="Issues" src="https://img.shields.io/github/issues/kingcanfish/MihoBar?style=flat-square&logo=github" />
  </a>
  <a href="https://github.com/kingcanfish/MihoBar/releases" target="_blank" rel="noopener noreferrer">
    <img alt="Downloads" src="https://img.shields.io/github/downloads/kingcanfish/MihoBar/total?style=flat-square&logo=github" />
  </a>
  <a href="https://github.com/kingcanfish/MihoBar/commits" target="_blank" rel="noopener noreferrer">
    <img alt="Last Commit" src="https://img.shields.io/github/last-commit/kingcanfish/MihoBar?style=flat-square&logo=github" />
  </a>
  <a href="https://github.com/kingcanfish/MihoBar/blob/main/LICENSE" target="_blank" rel="noopener noreferrer">
    <img alt="License" src="https://img.shields.io/github/license/kingcanfish/MihoBar?style=flat-square" />
  </a>
</p>

<p>
  📦 <a href="https://github.com/kingcanfish/MihoBar/releases"><strong>Releases</strong></a>
  ·
  📝 <a href="./CHANGELOG.md"><strong>更新日志</strong></a>
  ·
  🐛 <a href="https://github.com/kingcanfish/MihoBar/issues"><strong>问题反馈</strong></a>
</p>

</div>

## ✨ 特点

- 🪶 **极致轻量**：纯原生 `SwiftUI + AppKit`，零第三方依赖，无内核版体积约 **3 MB**
- 🪟 **macOS 原生质感**：按 Apple HIG 统一视觉层级与配色，在 macOS 26+ 支持系统原生 Liquid Glass（`NSGlassEffectView`）材质，并适配「增强对比度」
- 🔍 **高效节点管理**：代理组侧边弹窗内置**实时节点搜索**（支持空格多关键词与协议关键词）、**多层传输/安全协议栈展示**（如 `VLESS · TCP · Reality · Vision`、`VLESS · WS · TLS`、`Hysteria2 · QUIC · Salamander`）与单行/双行一键切换
- ⚡ **顺手的日常交互**：代理提供者一键全部更新、切换节点可选自动断开旧连接、延迟历史趋势与测速状态反馈、单节点与整组测速
- 📊 **实时可观测**：实时上下行速率与流量曲线、活动连接按实时上传/下载速率排序（悬停暂停重排）、规则按策略分组与过滤、日志多维检索
- 🔐 **系统深度集成**：特权 Helper 系统代理接管、TUN 模式、开机自启、Wi‑Fi（SSID）自动切换配置、远程 Mihomo 机器管理
- 🌍 **中英双语**：简体中文 / English，浅色 / 深色 / 跟随系统

### 📏 体积对比（macOS Finder 显示值，仅供参考）

| 客户端                |     体积 |
| --------------------- | -------: |
| MihoBar.app (No Core) |     3 MB |
| ClashMac.app          |  75.2 MB |
| Clash Verge.app       | 128.4 MB |
| Clash Party.app       | 496.7 MB |

## 📦 安装

**系统要求：** macOS 13 (Ventura)+ 🍎

### Homebrew（推荐）

```sh
brew tap kingcanfish/tap
brew install --cask mihobar
```

更新：

```sh
brew update && brew upgrade --cask mihobar
```

卸载：

```sh
brew uninstall --cask mihobar
# 同时清除应用数据
brew uninstall --zap --cask mihobar
```

### 手动安装

从 [GitHub Releases](https://github.com/kingcanfish/MihoBar/releases) 下载对应架构的 `.dmg`（Apple Silicon / Intel，支持内置内核版与无内核纯净版），将 `MihoBar.app` 拖入 `/Applications`。

> [!IMPORTANT]
>
> - ⚠️ 同一时间只让一个 mihomo / Clash 系客户端接管系统代理。
> - 📂 系统代理依赖打包后的 `.app`；请放到 `/Applications` 后再使用。
> - 🔑 第一次开启系统代理时输入管理员密码。Helper 会安装到系统目录，之后更新应用无需重复授权。开机自启仍需在「系统设置 → 通用 → 登录项」中允许 MihoBar。
> - 🔄 从旧版 ClashBar 升级到 MihoBar 时，首次启动会自动将原 `~/Library/Application Support/clashbar` 下的配置与内核复制到 `~/Library/Application Support/mihobar`。

## 🚀 快速上手

1. 🖱️ 点击菜单栏图标打开面板
2. 📥 在「节点」页选择或导入本地配置 / 远程订阅链接
3. ▶️ 点击启动或重启内核
4. 🎛️ 选择运行模式：`规则` / `全局` / `直连`
5. 📶 在代理组中搜索并切换节点、测速，确认可用后再开启系统代理或 TUN

## 🗺️ 功能一览

| 页面           | 内容                                                                 |
| -------------- | -------------------------------------------------------------------- |
| 🧭 节点        | 流量曲线、配置与订阅管理、系统代理 / TUN、节点搜索、多层协议栈与测速 |
| 📚 分流        | 规则统计、关键词筛选、按策略分组查看、Rule Provider 刷新             |
| 🌐 连接        | 活动连接过滤、按实时速率 / 流量排序（悬停暂停重排）、关闭单条 / 全部 |
| 🪵 日志        | 来源与级别过滤、关键词检索、复制与清空日志                           |
| ⚙️ 设置        | 语言、外观、状态栏样式、端口、代理绕过、远程机器与内核/Geo 维护      |

📁 运行时数据目录：`~/Library/Application Support/mihobar`  
🧩 内置内核路径：`~/Library/Application Support/mihobar/core/mihomo`

## 🛠️ 开发构建

```sh
# 依赖：Xcode / Swift 6.2+、macOS 13+
make build                 # 产出 dist/MihoBar.app（默认不含 Core）
make build WITH_CORE=1     # 打包并内置 mihomo 内核
make dist WITH_CORE=1      # 产出 .app + .dmg 与 .sha256
```

## 🙏 鸣谢

- 本项目基于 [Sitoi/ClashBar](https://github.com/Sitoi/ClashBar) 二次开发与深度改造，感谢原作者的开源贡献。
- 感谢 [MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo) 提供强大的代理内核能力。

## 📄 开源许可

本项目遵循 [GPL-3.0](./LICENSE) 开源协议。
