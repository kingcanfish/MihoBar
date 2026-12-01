<div align="center">

# MihoBar

Native macOS menu-bar network client built with `SwiftUI + AppKit`.  
Crafted with native macOS Liquid Glass and Apple HIG interactions — lightweight, fast, and all-in-one from the menu bar for profiles, node search, protocol stacks, rules, connections, and system proxy management. ✨

<p>
  <img alt="Platform" src="https://img.shields.io/badge/macOS-13%2B-111111?style=flat-square&logo=apple" />
  <img alt="Swift" src="https://img.shields.io/badge/Swift-6.2-F05138?style=flat-square&logo=swift" />
  <img alt="Build" src="https://img.shields.io/badge/Build-SwiftPM-0A84FF?style=flat-square" />
  <img alt="i18n" src="https://img.shields.io/badge/i18n-en%20%7C%20zh--Hans-34C759?style=flat-square" />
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
  <strong>English</strong>
  ·
  <a href="./README_ZH_CN.md">简体中文</a>
</p>

<p>
  📦 <a href="https://github.com/kingcanfish/MihoBar/releases"><strong>Releases</strong></a>
  ·
  📝 <a href="./CHANGELOG.md"><strong>Changelog</strong></a>
  ·
  🐛 <a href="https://github.com/kingcanfish/MihoBar/issues"><strong>Issues</strong></a>
</p>

</div>

## ✨ Features

- 🪶 **Ultra-Lightweight**: Pure native `SwiftUI + AppKit` with zero third-party dependencies (~**3 MB** for the no-core build)
- 🪟 **Native macOS Design**: Consistent Apple HIG typography and hierarchy, native Liquid Glass (`NSGlassEffectView`) on macOS 26+, and full Increase Contrast support
- 🔍 **Fast Node Management**: Side-attached group popover with **live node search** (multi-keyword and protocol matching), **multi-layer transport/security protocol stack display** (e.g., `VLESS · TCP · Reality · Vision`, `VLESS · WS · TLS`, `Hysteria2 · QUIC · Salamander`), and one-click compact / two-line layout toggle
- ⚡ **Smooth Daily Workflow**: One-click batch subscription updates, optional auto-close of existing connections on node switch, latency history sparklines, and single-node / full-group latency tests
- 📊 **Real-Time Observability**: Live upload/download speed and traffic chart, active connections sorted by live speed or traffic (with hover-to-pause reordering), rules grouped and filtered by policy, and multi-faceted log search
- 🔐 **Deep System Integration**: Privileged helper for system proxy control, TUN mode, launch at login, automatic Wi-Fi (SSID) profile switching, and remote controller management
- 🌍 **Bilingual & Adaptive**: English / Simplified Chinese, Light / Dark / System appearance

## 📦 Installation

**Requirements:** macOS 13 (Ventura)+ 🍎

### Homebrew (Recommended)

```sh
brew tap kingcanfish/tap
brew install --cask mihobar
```

Upgrade:

```sh
brew update && brew upgrade --cask mihobar
```

Uninstall:

```sh
brew uninstall --cask mihobar
# Remove all application data as well
brew uninstall --zap --cask mihobar
```

### Manual Installation

Download the `.dmg` matching your Mac architecture from [GitHub Releases](https://github.com/kingcanfish/MihoBar/releases) (Apple Silicon / Intel, bundled-core or no-core builds) and drag `MihoBar.app` into `/Applications`.

> [!IMPORTANT]
>
> - ⚠️ Run only one system-proxy management client at a time to avoid conflicts.
> - 📂 System proxy integration requires a packaged `.app`; move `MihoBar.app` to `/Applications` before use.
> - 🔑 Enabling the system proxy for the first time prompts for your administrator password to install the privileged helper (`com.mihobar.helper`). Subsequent app updates do not require re-authorization. For launch at login, allow MihoBar in **System Settings → General → Login Items**.

## 🚀 Quick Start

1. 🖱️ Click the menu-bar icon to open the popover
2. 📥 Select or import a local profile / remote subscription in the **Nodes** tab
3. ▶️ Start or restart the core service
4. 🎛️ Choose a routing mode: `Rule` / `Global` / `Direct`
5. 📶 Search, test latency, and pick a node, then enable System Proxy or TUN

## 🗺️ Overview

| Tab          | Capabilities                                                                                |
| ------------ | ------------------------------------------------------------------------------------------- |
| 🧭 Nodes     | Traffic chart, profiles & subscriptions, System Proxy / TUN, node search, protocol stack    |
| 📚 Rules     | Rule statistics, keyword filter, group by policy, rule provider refresh                     |
| 🌐 Activity  | Active connection filter, live speed / traffic sorting (hover to pause), close one / all    |
| 🪵 Logs      | Source & severity filters, keyword search, copy and clear logs                              |
| ⚙️ Settings  | Language, appearance, menu-bar style, ports, bypass rules, remote machines, and maintenance |

📁 Runtime data directory: `~/Library/Application Support/mihobar`

## 🛠️ Build from Source

```sh
# Requirements: Xcode / Swift 6.2+, macOS 13+
make build                 # Build dist/MihoBar.app (no-core by default)
make build WITH_CORE=1     # Build dist/MihoBar.app with bundled core
make dist WITH_CORE=1      # Build .app, .dmg, and .sha256 checksum
```

## 🙏 Acknowledgments

- Built upon and extensively customized from open-source community work. Thanks to the original author and all open-source contributors.

## ⚖️ Disclaimer

This project is intended for learning and research purposes only. Do not use it for any illegal purpose. Users are solely responsible for complying with the laws and regulations of their jurisdiction.

## 📄 License

Licensed under [GPL-3.0](./LICENSE).
