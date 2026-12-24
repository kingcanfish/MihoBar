## v0.5.11

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.5.11-10B981?style=flat-square)

> 流量图更清晰，上行流量不再看不见。

### 📝 更新日志 (Changelog)

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **流量图更清晰**：上行与下行拆分为左右两张图，各自使用独立刻度并标注最近一分钟的峰值，上行流量较小时也能看清变化；曲线更平滑，末端圆点标出当前速率，突发流量不再把其余时段压平。

---

## v0.5.10

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.5.10-10B981?style=flat-square)

> 节点列表滚动更流畅。

### 📝 更新日志 (Changelog)

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **节点列表滚动更流畅**：滚动节点列表时，经过鼠标的节点不再逐行高亮，停下后移动鼠标即恢复；节点地址的悬停提示只在当前悬停的节点上创建，长列表滚动时掉帧明显减少。

---

## v0.5.9

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.5.9-10B981?style=flat-square)

> 全面性能优化：面板更省电、列表更流畅，启动与重启核心时界面不再卡顿。

### 📝 更新日志 (Changelog)

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **后台刷新更省资源**：轮询数据没有变化时不再刷新界面或写入设置；打开面板时不再重复请求已在周期刷新中获取的数据；节点协议栈只在配置文件变化时重新解析。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **连接页更流畅**：连接数据改为在后台解码，并跳过超出展示上限的连接；连接行不再每次渲染都重新解析时间。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **列表渲染更轻**：日志行解析结果会被缓存，测速中的节点状态查询更快，面板与流量概览卡片减少了不必要的重绘。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **核心日志处理更高效**：核心输出按块切分并批量更新到界面，大量日志时占用更低。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **其他细节优化**：菜单栏图标不再绘制用不到的高倍位图；侧边弹窗在首次打开时才创建；读取控制器配置时只读一次文件；检查系统代理助手状态时减少多余的进程查询。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **启动或重启核心时界面卡顿**：启动、重启核心与校验配置改回在后台执行，不再阻塞界面。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **Wi-Fi 自动切换配置的稳定性**：Wi-Fi 变化的回调统一在主线程处理，避免并发修改监听状态。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **符号链接配置不刷新节点信息**：配置文件为符号链接时，修改或重新指向链接目标后，节点协议栈与节点地址也能及时更新。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **检查更新后的资源泄漏**：每次检查新版本后都会释放网络会话。

---

## v0.5.8

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.5.8-10B981?style=flat-square)

> 节点列表可直接看到每个节点的服务器地址，点击即可复制。

### 📝 更新日志 (Changelog)

**✨ 新功能 (Features)**

- ![New](https://img.shields.io/badge/New-10B981?style=flat-square) **节点列表显示节点地址**：节点弹窗在协议后显示节点的服务器地址，配置中写的是域名就显示域名、是 IP 就显示 IP；过长的地址会中间截断，点击即可复制完整地址。可通过弹窗顶部的按钮显示或隐藏，搜索节点时也会匹配地址。

---

## v0.5.7

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.5.7-10B981?style=flat-square)

> 远程订阅支持直接编辑，无需删除重新导入即可修改链接、文件名与自动更新设置。

### 📝 更新日志 (Changelog)

**✨ 新功能 (Features)**

- ![New](https://img.shields.io/badge/New-10B981?style=flat-square) **编辑远程订阅**：在配置列表中右键远程订阅，选择「编辑订阅…」即可修改订阅链接、文件名、自动更新开关与更新间隔。更换链接时会先下载并校验新内容，失败时订阅保持原样；重命名正在使用的配置会自动切换到新文件，已绑定的 Wi-Fi 规则也会同步更新。

---

## v0.5.6

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.5.6-10B981?style=flat-square)

> 进一步提升列表滚动流畅度，修复滚动到边缘后无法反向滚动的问题；切换界面语言改为重启客户端生效，核心保持运行。

### 📝 更新日志 (Changelog)

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **规则列表滚动更流畅**：界面文案改为启动时一次性加载，不再在渲染每一行时重复查找资源，规则页及其他列表滚动更顺滑。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **切换语言改为重启客户端生效**：在设置中切换界面语言时会先确认，随后客户端自动重新打开；核心保持运行，网络连接不会中断。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **首次启动跟随系统语言**：未选择过界面语言时，默认使用系统语言。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **滚动时不再弹出节点弹窗**：滚动过程中分组行经过鼠标位置不会触发弹窗，停止滚动后才会弹出。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **滚动到边缘后无法反向滚动**：修复用触控板滚动到列表顶部或底部后，不松手反向滚动没有反应的问题。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **提示框被面板遮挡**：修复面板打开时弹出的提示框可能显示在面板后方的问题。

---

## v0.5.5

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.5.5-10B981?style=flat-square)

> 大幅优化面板与节点列表的滚动流畅度，修复节点搜索时弹窗意外关闭的问题。

### 📝 更新日志 (Changelog)

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **滚动更流畅**：面板不再随流量数据每秒整体重绘，代理页的分组列表与节点弹窗滚动时不再周期性卡顿。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **大节点分组打开更快**：节点弹窗改为按需加载，节点排序、协议栈信息与弹窗宽度不再重复计算，数百节点的分组也能顺畅浏览。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **规则与连接列表优化**：鼠标悬停只重绘当前行；按策略分组的规则列表改为按需加载，展开包含大量规则的策略不再卡顿。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **分组图标即时显示**：分组图标缓存为缩略图，再次打开面板时直接显示，不再先空白后出现。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **搜索节点时弹窗不再意外关闭**：搜索筛选使节点弹窗变短后，即使鼠标落在弹窗之外，弹窗也会在搜索框有内容期间保持打开；可按 Esc 或选择节点关闭。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **主面板关闭时同步关闭节点弹窗**：关闭主面板会一并收起已打开的节点弹窗。

---

## v0.5.4

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.5.4-10B981?style=flat-square)

> 核心重启或配置重载后自动重测「自动选择」分组，避免订阅首个提示节点被短暂选中导致断流；启动自动测速不再清除手动固定的节点。

### 📝 更新日志 (Changelog)

**🐛 问题修复 (Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **重启与重载后自动重选最优节点**：核心重启、切换配置或订阅更新重载后，主动对未固定节点的自动选择（url-test）分组发起一次测速，立即按实测延迟重新选择节点，不再短暂停留在订阅首个提示节点上；启动时也会补测隐藏的自动选择分组。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **保留手动固定的节点**：启动时的自动测速会跳过已手动固定节点的自动选择 / 故障转移分组，修复每次启动客户端后手动固定选择被清除的问题；手动点击「全部测速」行为不变。

---

## v0.5.3

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.5.3-10B981?style=flat-square)

> 代理组节点列表新增「定位当前节点」按钮，节点较多或搜索筛选后也能一键滚动到当前选中的节点。

### 📝 更新日志 (Changelog)

**✨ 新功能 (Features)**

- ![New](https://img.shields.io/badge/New-10B981?style=flat-square) **一键定位当前节点**：代理组节点弹窗标题栏新增定位按钮，点击后平滑滚动到当前选中节点并居中展示；若搜索筛选隐藏了该节点，会自动清空搜索后定位，方便在长节点列表中快速回到当前线路。

---

## v0.5.2

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.5.2-10B981?style=flat-square)

> 扩展特权 Helper 支持安全终止高权限核心进程，解决开启 TUN 权限后停止或退出无法关闭核心的问题；右上角新增「仅退出客户端（保持核心运行）」按钮，满足后台常驻需求。

### 📝 更新日志 (Changelog)

**✨ 新功能与修复 (Features & Fixes)**

- ![New](https://img.shields.io/badge/New-10B981?style=flat-square) **新增「仅退出客户端」按钮**：面板右上角新增独立退出按钮，支持仅关闭菜单栏客户端界面，保持核心进程与代理服务继续在后台运行；原电源按钮则用于「退出（含核心）」。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **修复 TUN 权限下无法停止/退出核心**：特权 Helper（`com.mihobar.helper` v3）新增受路径白名单保护的核心进程终止能力；当普通信号返回 `EPERM` 时自动交由 Helper 优雅停止受管核心，并兼容清理此前分离运行在后台的受管核心进程。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **头部按钮排布与边界加固**：精准隔离校验子进程与正式核心的终止范围，优化 XPC 阻塞超时释放逻辑，并将顶部功能图标微调为紧凑尺寸以保留充足标题空间。

---

## v0.5.1

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.5.1-10B981?style=flat-square)

> 修复配置校验失败弹窗被菜单栏面板遮挡导致页面无响应的问题，新增 GEO 数据库国内 CDN 镜像自动兜底下载，并补全首次启动旧数据目录迁移。

### 📝 更新日志 (Changelog)

**🐛 问题修复与体验优化 (Fixes & Improvements)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **修复模态弹窗遮挡导致的页面卡死**：提升错误/提示类模态弹窗层级至菜单栏面板之上并主动前置显示，避免弹出后被主面板遮挡而阻断点击交互。
- ![New](https://img.shields.io/badge/New-10B981?style=flat-square) **GEO 资源国内镜像自动兜底下载**：核心启动校验前自动检测缺失或损坏的 `geoip.metadb`、`GeoSite.dat`、`GeoIP.dat`、`Country.mmdb`、`ASN.mmdb`，优先通过国内可直连的 CDN 镜像源（`testingcf` / `fastly` / `gcore` / `cdn.jsdelivr.net`）原子化下载并在校验遇到 GEO 超时时自动补齐重试，避免首次无代理环境下校验超时卡住。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **补全旧目录迁移与自动回填**：迁移旧版数据时一并迁移根目录 GEO 数据库及规则集目录，若已存在残缺 GEO 文件则在启动时自动回填修复。

---

## v0.5.0

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.5.0-10B981?style=flat-square)

> 项目正式更名为 **MihoBar**（`kingcanfish/MihoBar`），同步更新应用名称、构建产物、特权 Helper 标识、README 文档及 Homebrew Cask（`brew install --cask mihobar`）；首次启动自动兼容迁移原有本地配置与核心数据。

### 📝 更新日志 (Changelog)

**🚀 品牌与分发更新 (Rebrand & Distribution)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **全面更名为 MihoBar**：应用名称、可执行文件、Bundle ID（`com.mihobar`）、系统代理特权 Helper（`com.mihobar.helper`）、DMG 构建产物与更新检查接口统一迁移至 `MihoBar` / `kingcanfish/MihoBar`。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **无感迁移旧数据**：运行时数据目录切换为 `~/Library/Application Support/mihobar`，首次启动会自动复制原有配置、订阅缓存与核心文件，升级不丢失数据。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **文档与 Homebrew Cask 更新**：重写 README 与文档；Homebrew Tap 新增 `mihobar` Cask，可通过 `brew install --cask mihobar` 安装升级。

---

## v0.4.10

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.4.10-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新为代理组节点列表新增多层传输/安全协议栈展示，并支持在弹窗顶部一键切换详细视图与紧凑单行视图。

### 📝 更新日志 (Changelog)

**✨ 新功能 (Features)**

- ![New](https://img.shields.io/badge/New-10B981?style=flat-square) **节点多层协议栈展示**：自动解析当前本地配置与代理提供者中的节点传输及安全层信息，以两行紧凑布局展示完整协议栈（如 `VLESS · TCP · Reality · Vision`、`VLESS · WS · TLS`、`Hysteria2 · QUIC · Salamander`、`SS · aes-256-gcm · obfs-tls` 以及 `smux` / `dialer-proxy`），远程机器模式自动回退到内核 API 协议类型。
- ![New](https://img.shields.io/badge/New-10B981?style=flat-square) **协议栈显示开关与搜索联动**：节点弹窗标题栏新增快捷切换按钮，可实时在两行详细协议栈与单行简洁模式间切换并记住偏好；节点搜索同时支持按传输层与安全层关键词（如 `reality`、`ws`、`grpc`、`vision`）快速筛选。

---

## v0.4.9

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.4.9-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新在代理组侧边弹出的节点列表顶部新增搜索功能，节点较多时可直接按名称或协议类型快速定位。

### 📝 更新日志 (Changelog)

**✨ 新功能 (Features)**

- ![New](https://img.shields.io/badge/New-10B981?style=flat-square) **代理组节点搜索**：代理组侧边弹窗顶部新增固定搜索框，支持大小写不敏感与空格分隔多关键词匹配节点名称和协议类型，实时显示「匹配数 / 总数」并提供一键清空与 `Esc` 快捷清空/关闭；弹窗高度随筛选结果自适应收缩并保持顶部位置固定。

---

## v0.4.8

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.4.8-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新为代理提供者新增「全部更新」按钮，一次更新所有订阅，不用再逐个点刷新。

### 📝 更新日志 (Changelog)

**✨ 新功能 (Features)**

- ![New](https://img.shields.io/badge/New-10B981?style=flat-square) **代理提供者全部更新**：代理提供者标题栏新增「全部更新」按钮，依次更新所有提供者；更新中各行刷新按钮同步转圈，每个提供者更新完成后立即刷新其更新时间与节点数，单个失败不影响其余提供者。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **分流显示切换按钮**：列表 / 按策略分组的切换按钮只是切换显示方式，不再使用选中高亮，与旁边的刷新按钮样式一致。

---

## v0.4.7

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.4.7-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新按 Apple 人机界面指南重新梳理了界面配色：强调色只用在开关、选中项等交互状态上，模式切换、标签页和各类按钮改为中性色，整体不再一片蓝；同时提升了文字对比度，并支持系统的"增强对比度"设置。

### 📝 更新日志 (Changelog)

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **配色统一**：规则 / 全局 / 直连改为中性分段控件，标签页、图标开关、筛选标签的选中态改为中性灰；强调色只保留给系统开关、选中节点等交互状态，并跟随系统强调色设置。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **颜色含义不再混用**：下载流量改用青色，与强调色区分；额度进度条默认中性灰，接近用完时变橙、变红；日志协议标签改为中性色，不再与警告、正常状态色混淆。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **按钮更协调**：设置页"系统维护"等次要按钮不再是玻璃面板上的亮灰块；面板行悬停改为浅灰，下拉菜单保持系统原生高亮。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **可读性与无障碍**：更新时间、时间戳、列标题等说明文字对比度提升；复制成功改为绿色对勾，不再白字绿底；开启系统"增强对比度"后面板灰底与边框自动加深；顶部状态圆点支持悬停提示和读屏，连接失败时显示感叹号图标。

---

## v0.4.6

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.4.6-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新新增「切换节点时断开旧连接」：网络不好换节点时，已经建立在旧节点上的连接会被断开并通过新节点重连，切换立刻生效，不用再手动关连接。

### 📝 更新日志 (Changelog)

**✨ 新功能 (Features)**

- ![New](https://img.shields.io/badge/New-10B981?style=flat-square) **切换节点时断开旧连接**：在「核心设置」中开启后（默认关闭），切换策略组节点时只断开仍走旧节点的连接，直连和其他策略组的连接不受影响；url-test / fallback 组以内核实际选中的节点为准，mihomo 内部的下载与升级连接不会被断开。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **fallback 组切换误报失败**：在 fallback 组中选择失效节点时，mihomo 会先重新测速（最多约 5 秒），原先 2 秒超时导致切换被误报为失败；现在超时延长至 10 秒，超时后也会以组的实际选中状态判断结果。

---

## v0.4.5

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.4.5-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新优化一键测速：测速过程中旧延迟会变淡显示，测完恢复正常亮度，一眼就能区分本轮结果和上一轮结果；测不通的节点也不再残留旧延迟。

### 📝 更新日志 (Changelog)

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **测速中状态**：一键测速按钮在测速期间转圈并防止重复触发；组测速时，组行和该组成员节点的延迟变淡并显示测速中状态，测完恢复。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **测失败的节点残留旧延迟**：mihomo 组测速接口只返回测通的节点，测不通的节点原先会继续显示上次的延迟；现在统一显示为超时。

---

## v0.4.4

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.4.4-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新优化模式切换控件：规则 / 全局 / 直连改为三个等宽原生按钮，并统一选中与未选中状态的圆角轮廓，避免选中项显得像直角矩形。

### 📝 更新日志 (Changelog)

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **模式切换原生按钮**：规则 / 全局 / 直连改用三个等宽的原生 Liquid Glass 按钮，选中项使用强调色，保留单次点击切换与防闪烁处理。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **模式按钮圆角不一致**：选中态与未选中态原先由不同按钮样式绘制圆角，导致选中项看起来偏方；现在统一为相同的大号圆角矩形轮廓。

---

## v0.4.3

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.4.3-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 修复 v0.4.2 中模式切换控件缩成居中一小块的问题。

### 📝 更新日志 (Changelog)

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **模式切换没有铺满整行**：SwiftUI 分段控件会按文字宽度紧凑显示并忽略外部宽度，改用 `NSSegmentedControl` 并让各段平分整行宽度。

---

## v0.4.2

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.4.2-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新聚焦 **面板观感与节点列表**：macOS 26 及以上的主面板与侧边子菜单改由系统原生 Liquid Glass（`NSGlassEffectView`）承载，去掉了边缘黑框与圆角外的尖角阴影；底栏改为状态栏样式，模式切换换成系统分段控件。同时修复订阅节点无法单独测速的问题，节点子菜单按节点名定宽、打开时不再左右跳动。

### 📝 更新日志 (Changelog)

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **原生 Liquid Glass**：主面板与侧边子菜单使用 AppKit 原生玻璃，阴影由玻璃自身绘制并留出透明边距，不再出现深色描边与被裁切的尖角。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **底栏重设计**：去掉底框，改为细分隔线加单行状态栏，左侧 mihomo 版本与内核更新，右侧应用版本，有新版本时显示蓝色提示。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **模式切换**：规则 / 全局 / 直连改用系统原生分段控件。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **节点子菜单**：宽度按组内最长节点名计算，节点名完整显示；超长名称悬停时横向滚动；单节点测速按钮移到延迟数字之后，悬停时不再遮挡延迟。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **订阅节点单独测速失效**：mihomo 的 `/proxies` 不包含订阅提供者中的节点，改走提供者的 healthcheck 接口；测速失败显示为超时，不再把内核连接标记为异常。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **打开面板时底部闪白**：底栏不再使用会先按浅色外观绘制的窗口背景色。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **切换模式时文字闪烁**：切换期间不再禁用分段控件。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **节点子菜单左右跳动与右侧空白**：宽度在弹出前确定；滚动区域不再为常驻滚动条预留空白；子菜单贴齐主面板玻璃边缘。

---

## v0.4.1

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.4.1-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新聚焦 **连接页的排序体验**：新增按实时上传 / 下载速度排序，排序依据与升降序拆分为两个独立控件；鼠标停在列表上时暂停重排，避免目标行跳走。同时流量配色由蓝绿改为橙蓝、数字回归正文颜色，浅色模式下更易读；并修复连接页下拉菜单在空间不足时被截断的问题。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **按速度排序连接**：mihomo 只提供每条连接的累计字节数，ClashBar 以相邻两次快照的差值除以实际间隔得出实时速度，并做轻度平滑避免排名随瞬时波动来回交换；排序依据新增「下载速度 / 上传速度」，此时连接行的 ↑ ↓ 列显示实时速率（空闲为 `–`）。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **排序依据与方向分离**：排序依据（默认顺序 / 连接时间 / 下载速度 / 上传速度 / 下载流量 / 上传流量 / 总流量）与升降序按钮独立设置并记忆；旧版的组合排序设置会自动迁移。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **悬停暂停重排**：鼠标位于连接列表上时，已显示的行保持位置、数据照常刷新，新连接追加到末尾；移开后立即按当前排序重排。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **流量配色**：上传 / 下载由蓝绿改为橙 / 蓝，颜色只用于箭头与曲线，数字使用正文颜色，浅色模式下更易读，对色弱用户也更友好。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **下拉菜单被截断**：下拉胶囊不再被压缩截断；连接页控制栏在空间不足时依次隐藏胶囊图标与计数徽标，分流页策略菜单对过长的策略组名限宽并显示省略号。

---

## v0.4.0

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.4.0-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新是一次 **菜单栏面板的界面与交互重设计**：按 macOS 原生设计规范重做了面板的视觉层级与控件反馈——字体回归 SF Pro，图标统一为单色、颜色只用来表达状态，所有可点击元素都有一致的「静止 / 悬停 / 按下 / 开启」反馈；在 macOS 26 及以上面板与侧边弹出菜单使用系统 Liquid Glass 材质。同时应用更新检查与 Homebrew 安装源切换到本仓库（`kingcanfish/ClashBar`、`kingcanfish/tap`）。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **Liquid Glass 面板**：macOS 26+ 上主面板与侧边弹出菜单使用系统 `glassEffect` 材质，低版本系统自动回退到原有毛玻璃材质。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **统一的按钮交互规范**：新增图标按钮、列表行、胶囊按钮、分段控件、胶囊下拉菜单等共享样式，静止时即有浅底以示可点，悬停加深、按下加深并轻微缩放，开关类按钮开启时显示强调色底。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **模式与标签页**：代理模式改为原生分段控件样式（选中项为浮起滑块），标签页选中项以强调色胶囊标示；切换标签页改为即时切换，避免半透明背景下新旧页面叠影。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **节点页分组布局**：流量概览、快捷设置、代理提供者、代理组分别置于圆角分组卡片；代理组行右侧以 › 提示可展开节点列表，测速按钮仅在悬停时出现。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **TUN 协议栈选择**：由需双击的四个标签改为胶囊下拉菜单，单击展开、选择后生效，避免误触重启 TUN。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **面板高度上限**：面板最高 640pt，头部与底栏固定、内容区滚动，不再在高屏幕上铺满整屏。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **输入框与下拉菜单**：过滤框、端口与代理例外输入框改为自绘样式（聚焦时强调色描边），连接 / 分流 / 日志页的下拉筛选统一为胶囊样式。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **更新源切换**：应用内版本检查与发布页链接指向 `kingcanfish/ClashBar`，Homebrew Cask 发布到 `kingcanfish/tap`。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **深色模式输入框闪白**：修复原生圆角输入框在玻璃面板上切换标签页时先绘制为浅色再变为深色的问题。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **订阅到期误报**：订阅剩余天数仅在 15 天内到期时以橙色提示。

---

## v0.3.6

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.3.6-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新是针对 v0.3.5 的 **系统代理 Helper 安装修复**：修复从 `.dmg` 下载安装的场景下，管理员授权装入的 Helper 二进制与 LaunchDaemon plist 仍带 `com.apple.quarantine` 隔离属性、被系统以「Launch Constraint Violation / Refusing to execute quarantined file」拒绝加载，导致「Helper 已授权但系统代理开关开了不生效」的问题；同时修正安装脚本吞掉 `bootstrap` / `kickstart` 失败却照样写入「已安装」版本标记、使坏状态无法自动重试的缺陷。Helper 版本号一并升到 2，老的坏安装会被强制重装恢复。

### 📝 更新日志 (Changelog)

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **安装失败不再写入成功标记**：安装脚本在 `set -e` 下把 `launchctl bootstrap`（失败时先 `bootout` 再重试一次）与 `kickstart` 改为硬失败，版本标记 `echo` 放在最后一步——任何一步加载失败都会以非零退出并把 `stderr` 原文透传回 App，不再写入版本文件，保证下次启动能重新触发安装恢复，而不是被永久锁死在「已安装但不生效」的状态。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **安装现状检查纳入隔离属性**：`installedHelperIsCurrent()` 除比对版本、校验二进制可执行与 plist 存在外，新增对两个目标文件 `com.apple.quarantine` 属性的检查；只要任一文件仍带隔离属性即视为「未正确安装」，自动重新走授权安装流程。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **Helper 安装后仍带隔离属性导致系统代理不生效**：修复 v0.3.5 中经管理员授权装入 `/Library/PrivilegedHelperTools/com.clashbar.helper` 与 `/Library/LaunchDaemons/com.clashbar.helper.plist` 的文件仍残留 `com.apple.quarantine` 的问题。根因是由带隔离标记的 `.app`（下载安装场景）创建的文件会被内核重新盖上隔离属性，仅靠 `cp -X` 不拷贝源 xattr 并不足够；现在拷贝后显式 `xattr -c` + `xattr -d com.apple.quarantine` 清除隔离属性，并在 `bootstrap` 前校验，若仍残留则直接失败退出，不再让被系统拒绝加载的 Helper 静默留下「已安装」标记。

---

## v0.3.5

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.3.5-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新聚焦 **系统代理 Helper 安装方式重构与 TUN 协议栈记忆**：系统代理 Helper 从 `SMAppService` 登录项方式改为「管理员授权直装」——首次开启系统代理输入一次管理员密码，Helper 即被安装到系统目录 `/Library/PrivilegedHelperTools`，之后更新 App 不再失效、无需重新批准后台项目；同时 TUN 协议栈选择改为持久记忆，退出 / 重启 App、重启或启停内核后都会自动恢复到上次选择的栈，而不再回落 `mixed`。此外状态栏图标改为离屏合成单张模板图，渲染路径更简洁；资源包定位与图标加载逻辑进一步收敛。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **系统代理 Helper 管理员授权安装**：系统代理 Helper 不再走 `SMAppService` 登录项注册与「后台项目批准」链路，改为通过 `osascript ... with administrator privileges` 一次性授权后，用 `cp -X` 将 Helper 二进制与 plist 安装到 `/Library/PrivilegedHelperTools` 及 `/Library/LaunchDaemons`，并写入版本文件、`launchctl bootstrap` + `kickstart` 拉起。首次开启系统代理时输入一次管理员密码即可，之后 **更新 App 不会导致 Helper 失效**，也不需要再去「系统设置 → 登录项」重复批准；仅当版本文件与当前 Helper 版本不一致时才会重新请求授权安装。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **TUN 协议栈记忆持久化**：记住用户在 Proxy 快捷区选择的 TUN 协议栈；退出 / 重启 App、重启或启停内核后，开启 TUN 会自动恢复到上次选择的栈，而不再无条件回落 `mixed`。仅当配置文件本身未声明 stack 时才使用保存值，本地目标才写入记忆（远程目标不持久化），启动时若运行态栈与偏好一致则跳过多余 PATCH。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **状态栏图标离屏合成**：`StatusItemContentView` 不再继承 `NSView`，改为纯 `@MainActor` 类，把图标与速率文字离屏合成为单张模板图直接赋给 `statusItem.button.image`，移除子视图、AutoLayout 约束、透明占位图与 layout 逻辑，渲染路径更短、状态栏刷新更直接。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **系统代理 Helper 状态精简**：围绕新的安装方式重整 Helper 健康检查与错误分支，移除「后台项目授权 / 签名不匹配 / 需批准」等旧登录项相关状态，统一为「已安装 / 授权取消 / 安装失败」等更贴合实际的诊断与提示；`TunPermissionService` 也复用同一套 `AdministratorShell` 授权封装。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **资源包定位与图标加载简化**：收敛 `AppResourceBundleLocator` 与 `BrandIcon` 的资源查找逻辑，减少冗余分支，避免打包环境下的资源定位问题。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **文档与打包脚本更新**：文档站同步系统代理排障步骤（首次授权、取消后需再开一次、更新 App 无需重复批准），并补充删除 App 前手动卸载 Helper 的命令；README 增补 Linux DO 社区致谢，图标预处理脚本一并优化。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **更新 App 后系统代理 Helper 失效**：修复此前经 `SMAppService` 注册的 Helper 在 App 更新后需要重新批准后台项目、否则系统代理开关「开了不生效」的问题；Helper 现直装到系统目录并带版本标记，App 更新不再影响已安装的 Helper。

---

## v0.3.4

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.3.4-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新在 **架构瘦身与窗口行为收敛** 的基础上，补齐了一批日常可感知的体验改进：TUN 协议栈支持双击直接切换（含新的 `mips` 栈选项）、日志面板新增等级切换、状态栏流量曲线保留后台历史、远程订阅内容未变化时跳过重载。工程侧删除了 Repositories 与 UseCases 两层「单一实现」的间接抽象，把逻辑收敛回 Services 与 AppViewModel，减少约 500 行冗余胶水代码而不改变外部行为；同时新增窗口抑制逻辑，彻底禁用 macOS 的窗口状态恢复，避免这个纯菜单栏 App 在启动或系统恢复会话后弹出多余的空白窗口。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **TUN 协议栈双击切换**：Proxy 快捷区的 TUN 协议栈 chip 新增双击入口，无论当前 TUN 是否已开，双击某个协议栈即以该栈开启 TUN（`enable`+`stack` 原子 PATCH，不再回落 `mixed`）；同栈且已开则跳过，关闭仍由行尾开关负责，切换成功后写入「TUN 协议栈已切换为 %@」日志并附悬停/无障碍提示。协议栈选项新增 `mips`（`system` / `gvisor` / `mixed` / `mips`）。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **mips 协议栈内核版本守卫**：`mips` 协议栈需要 Mihomo v1.19.31 及以上内核；当前内核低于该版本（或版本无法解析）时，`mips` chip 自动置灰、悬停提示「需升级内核」，点击不会真正下发切换，运行中的 TUN 协议栈保持不变，仅弹出状态栏横幅并记录一条 warning 日志引导升级。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **日志面板等级切换**：Logs 页新增日志等级切换——客户端侧提供按等级筛选的多选 chip（不选即显示全部），仅过滤面板展示内容；同时提供直接调整 Mihomo 内核 `log-level` 的菜单（`ConfigLogLevel` 全部取值，当前值打勾），从源头控制内核输出的日志详细程度。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **流量曲线保留后台历史**：状态栏流量 sparkline 改为后台持续采样、面板关闭时不再清空历史曲线（仅重置累计总量）；重新打开菜单时直接显示已有趋势曲线，不再每次从零开始爬升。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **远程订阅内容未变时跳过重载**：远程配置下载后按内容比对，若与磁盘现有文件完全一致则不写盘、也不刷新状态或重载内核（`writeConfigData` 返回是否真正写入，仅在写入时触发 reload），避免相同订阅内容触发无意义的内核 reload。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **移除 Repositories / UseCases 间接层**：删除全部只有单一实现的 Repository 与 UseCase 包装类型，把对应逻辑内联回 Config / Core / MihomoAPI / SystemProxy / Tun 等 Services 以及 AppViewModel 各扩展；净减约 500 行胶水代码，调用链更短，外部行为保持不变。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **窗口状态恢复关闭**：注册 `NSQuitAlwaysKeepsWindows=false`、`applicationSupportsSecureRestorableState=false`，并对 `applicationShouldOpenUntitledFile` / `reopen` 做拦截，杜绝这个菜单栏 App 因系统会话恢复而残留的无用窗口。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **日志来源筛选文案精简**：日志来源筛选项「全部来源」精简为「全部」（英文对应 `All`），与其它筛选 chip 的措辞长度对齐。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **品牌图标资源更新**：重新导出运行 / 休眠 / TUN 状态品牌图标与文档站 Logo 资源。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **启动/恢复后弹出空白窗口**：新增窗口抑制逻辑，在启动、激活及窗口成为 key/main 时排除非面板窗口（跳过 `NSPanel`、StatusBar / MenuBar / Popover / Alert / 全屏过渡窗口与 sheet），把系统会话恢复或 SwiftUI `Settings` 场景产生的空白窗口即时 `orderOut` + `close`，不再有多余窗口一闪而过或停留。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **打包脚本 `format_bytes` 静默失效**：修复打包脚本中 awk 字节格式化误用保留字 `index` 作为循环变量、在部分 awk 实现下不报错也不换算单位的问题，改用 `idx` 变量。

---

## v0.3.3

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.3.3-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新集中在 **内核日志洪泛治理与菜单栏快捷键可用性**：修复 mihomo TUN 句柄失效后日志刷屏导致 ClashBar 内存涨到 3.2 GB、CPU 占用 230% 的问题，在日志管道源头加入限流与重复折叠；同时修复菜单命令状态冻结（`⌘E` 永久灰掉）和大写快捷键被隐式附加 `⇧` 的问题，补齐 `⌃⌘1/2/3` 模式切换，并为所有快捷键操作补上状态栏横幅反馈。此外菜单栏图标在 TUN 模式下有了独立形态，代理页新增延迟历史显示开关，文档站也上线了自动生成的更新日志页面。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **模式切换快捷键**：新增 `⌃⌘1` / `⌃⌘2` / `⌃⌘3` 分别切换到 Rule / Global / Direct 模式，内核不可用时自动置灰。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **快捷键操作横幅反馈**：菜单栏快捷键在面板关闭时触发也会给出确认——系统代理开关、TUN 开关、模式切换、内核启动/重启/停止、复制终端代理命令成功后都会弹出状态栏横幅，不再出现「按了没反应」的错觉。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **菜单栏 TUN 图标**：新增 BrandTun 品牌图标，内核运行且 TUN 开启时替换为 TUN 形态图标，一眼区分当前是否走 TUN；缺图时回退到运行图标，避免品牌图与 SF Symbol 互跳。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **延迟历史显示开关**：代理组标题栏新增开关，可在「最近 4 次延迟信号条」与「仅最新一次延迟」之间切换，状态本地持久化；代理组行与节点弹窗同步生效。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **文档站更新日志页**：文档站新增 Changelog 页面，直接解析仓库 `CHANGELOG.md` 生成版本时间线，无需手工同步两份内容。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **移除「重新加载配置」菜单项**：删除快捷操作菜单中的重载配置入口与 `⌘R` 快捷键，配置变更已由文件监听自动处理，文档同步更新。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **状态栏渲染去重简化**：删除与 `MenuBarDisplay` 逐字段重复的 `StatusItemRenderKey`，渲染键直接复用显示模型，仅在使用品牌图标时忽略 symbolName，减少一层等价类型。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **品牌图标资源瘦身**：重新压缩运行 / 休眠状态图标资源，单张体积减少约 60%。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **文档站工程重构与部署**：文档站迁移到 `src/` 目录结构、改用 OpenNext + Cloudflare Workers 部署，移除自定义 MDX loader 与 shim，补充站点图标、缓存头与中间件配置。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **核心日志洪泛导致内存与 CPU 失控** (#102, #88)：修复 mihomo TUN 文件描述符失效后以约 16 万行/秒重复输出 `batch read packet` 错误，日志管道逐行回调、逐行创建主线程任务，导致任务队列与字符串无限堆积、ClashBar 占用 3.2 GB 内存和 230% CPU 的问题；现在在日志管道源头加入背压闸门（1 秒窗口内折叠连续重复行并限流 200 行，丢弃数量随下一条日志一并报出），下游日志缓冲与写盘队列随之自动有界，写盘频率从约 4000 次/秒降至约 5 次/秒。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **菜单命令状态冻结、`⌘E` 永久不可用**：修复菜单命令内联在 `App` 中导致不观察应用状态，`.disabled(...)` 与按钮标题被冻结在启动时刻的问题；此前 TUN 开关与内核启停命令会一直保持启动瞬间的禁用状态，与面板中实际可用的开关互相矛盾。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **快捷键被隐式附加 `⇧`**：修复快捷键使用大写字母定义时系统会把输入该字符所需的 `⇧` 折进组合键的问题（`⌘R` 实际变成 `⌘⇧R`），现统一使用小写字符定义。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **内核重启期间系统代理恢复报错**：修复内核重启时写入配置目录触发的文件事件会取消正在执行的防抖任务，导致系统代理恢复流程抛出 `URLError.cancelled` 的问题。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **延迟信号条显示错位**：修复关闭延迟历史时保留的是最矮的一根信号条而非代表最新延迟的那根的问题。

---

## v0.3.2

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.3.2-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新集中在 **延迟趋势可视化与官方文档站上线**：节点延迟从「单次结果」升级为保留最近 4 次样本，代理组列表与节点弹窗以信号条形式展示近期趋势；本地测速与 API/提供者历史会合并保留，刷新后不再轻易丢掉刚测出的结果。同时新增完整的 ClashBar 文档站（快速开始、功能总览、排障等），并重写 README 入口与站内链接。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **延迟趋势信号条**：代理组当前节点行与节点弹窗的延迟展示由单色块改为最多 4 根信号条，按时间对齐最近若干次延迟样本并着色；最新一次延迟仍以等宽数字显示，超时继续显示「超时」文案而非 0。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **官方文档站**：新增基于 Fumadocs 的文档站点，覆盖快速开始（含 Core / 无 Core）、配置与订阅、日常使用、系统代理与 TUN、SSID 策略、远程机器、设置维护、常见问题与关于页；README 同步指向 [clashbar.sitoi.cn](https://clashbar.sitoi.cn)。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **延迟样本链路重构**：接口与模型由「仅最新延迟」改为最近 4 次样本序列；组测速 / 单节点测速写入同一套样本，并与 Mihomo API 返回的 history 合并，避免面板刷新后本地测量结果被覆盖。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **提供者与嵌套组回填**：解析代理提供者节点的类型与延迟历史，补充展示用类型信息；延迟查询沿选择链回退到实际叶子节点样本，嵌套代理组展示更准确。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **文档入口与链接维护**：精简主 README 安装与上手说明，统一官网与 Releases 链接；文档站内链改为 `/docs/*` 绝对路径，避免无尾斜杠路由下相对链接失效。

---

## v0.3.1

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.3.1-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新集中在 **代理组图标展示与长期运行稳定性**：代理组现在可展示 Mihomo 配置返回的远程图标，并通过内存与磁盘缓存减少重复下载；同时重构配置文件监听、网络恢复、远程主机探测、日志写入与菜单栏状态刷新，提升配置编辑、网络切换和应用退出等场景下的可靠性与响应效率。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **代理组远程图标**：支持读取并展示 Mihomo 代理组返回的图标地址，在代理组列表和节点弹窗标题中呈现对应图标；图标采用内存与磁盘双层缓存，并限制单文件大小、缓存总量与文件数量，减少重复请求和长期磁盘占用。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **配置文件监听升级**：使用文件系统事件监听配置目录与当前选中的 YAML 文件，替代持续轮询；新增、删除、重命名及直接编辑配置后可及时刷新列表，并仅在当前配置实际变化时重启本地内核。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **网络恢复流程简化**：网络状态监控改为始终启用，断网时自动暂停内核与轮询、网络恢复后自动继续运行，并移除不再需要的「断网停核」开关，减少状态分支和恢复失败风险。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **菜单栏刷新性能优化**：拆分代理、流量、日志与状态栏数据的观察范围，仅在数据真正变化时触发对应界面刷新，降低实时流量、日志和代理状态更新造成的无关重绘。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **远程主机连接检测优化**：复用网络会话并统一管理连接探测任务，新的检查会取消旧请求，避免过期结果覆盖当前状态；删除或修改远程主机时也会同步清理相关任务。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **应用生命周期与日志处理增强**：统一应用依赖和后台任务的启动、取消流程，退出前等待 ClashBar 与 Mihomo 日志写入完成，并保持日志轮转顺序，减少任务残留与日志丢失。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **修复直接编辑配置未被发现的问题**：补充对当前配置文件本身的监听，可识别编辑器原地写入以及原子替换文件等保存方式，避免修改后配置列表或内核未刷新。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **修复远程图标缓存异常**：合并同一地址的并发下载，校验 HTTP 状态与图片数据，并使用原子写入和缓存清理，避免无效响应、损坏文件或重复请求影响图标显示。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **修复远程连接状态被旧请求覆盖的问题**：为探测任务增加取消与代次校验，防止慢请求在目标切换、配置修改或主机删除后写回过期状态。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **修复版本信息缺失时的请求标识**：无法读取 Mihomo 版本时使用默认版本作为 User-Agent 回退值，不再发送包含 `unknown` 的请求标识，提高远程配置请求兼容性。

---

## v0.3.0

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.3.0-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新集中在 **Geo 数据库一键更新与延迟显示、菜单栏交互细节打磨**：System 维护区新增「更新 Geo 数据库」按钮，内核运行时可直接调用 mihomo `/upgrade/geo` 接口刷新 GeoIP / GeoSite 数据，并带进行中 / 成功 / 失败状态反馈与日志，无需重启内核或手动替换数据库文件；代理组路由行与节点弹窗的延迟徽章改为「迷你色块 + 等宽数字」呈现，纵向对比更整齐、可读性更好，超时节点直接显示「超时」文案而不再展示无意义的 0；顶部品牌图标也变为可点击入口，一键打开项目主页。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **Geo 数据库一键更新**：在 System 设置页「系统维护」区域新增「更新 Geo 数据库」按钮，内核运行时可直接触发 mihomo `/upgrade/geo` 接口刷新 GeoIP / GeoSite 数据库；更新过程中按钮展示进行中状态，完成后给出成功 / 失败反馈并写入日志，约 4 秒后自动恢复，无需重启内核或手动替换数据库文件。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **点击顶部图标访问项目主页**：菜单栏顶部的 ClashBar 品牌图标改为可点击入口，单击即可在浏览器打开项目 GitHub 主页，并补齐悬停提示与无障碍标签。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **延迟徽章视觉重做**：代理组路由行与代理组节点弹窗的延迟显示统一改为「迷你色块 + 等宽数字」徽章，色块按延迟高低着色、数字使用等宽字体，多节点纵向对比时更整齐易读；同时移除组路由行末尾冗余的箭头图标并微调列宽，为延迟列留出更多空间。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **超时延迟显示文案而非 0**：延迟徽章在节点超时（延迟为 0）时直接显示「超时 / Timeout」文案，不再展示无意义的「0」，节点状态更直观。

---

## v0.2.9

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.2.9-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新集中在 **规则页面的筛选检索体验与菜单栏快捷键重构**：分流（Rules）页面新增按类型 / 策略筛选、关键字搜索与按策略分组折叠展示，分组状态本地持久化，规则数量再多也能快速定位；菜单栏命令菜单整合为统一的「快捷操作」菜单，把系统代理、TUN、复制代理命令、重载配置等常用动作集中并补齐快捷键。同时把规则保留上限大幅提升以适配大型规则集，并修复状态栏 M/s 量级速率文本被截断的问题。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **规则筛选、搜索与分组**：分流页面新增类型（域名 / IP / 规则集 / 其他）与策略 chip 筛选、关键字搜索，类型 chip 实时显示命中计数；支持按策略分组折叠展示，分组开关状态本地持久化，规则较多时能更快定位目标规则。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **菜单栏快捷操作菜单**：将原有 Core / Actions 命令菜单整合为统一的「快捷操作」菜单，集中系统代理开关、TUN 模式开关、复制本地 / 当前控制端代理命令、重新加载配置等常用动作，并补齐 `⌘S` / `⌘E` / `⌘C` / `⌘⌥C` / `⌘R` 等快捷键。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **规则保留上限提升**：规则保留上限从 100 条提升至 20,000 条（等效无限制），适配大型规则集；该上限仅用于防止异常配置撑爆内存。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **筛选组件复用**：提取共享的筛选 chip 组件，日志页改为复用同一实现，筛选交互在规则页与日志页保持一致。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **状态栏速率文本截断**：修复状态栏在 M/s 量级速率下文本被截断的问题，将速率显示宽度从 38 调整为 43。

---

## v0.2.8

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.2.8-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新集中在 **日志文件体积治理、软链接配置的完整支持、配置校验报错体验与 UI 主题统一**：磁盘日志改为基于大小的滚动归档（单文件 10MB、保留 5 份），彻底告别无限膨胀；软链接配置现在能正确出现在列表中、用自身目录作为内核工作目录并参与外部改动检测；配置校验失败弹窗支持滚动查看长报错、一键复制详情，并针对 GEO 相关错误给出排查提示；同时把全局 UI 收敛到统一主题常量与系统原生配色。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **配置校验错误可滚动查看与复制**：配置校验失败弹窗改为可滚动视图，支持完整查看超长错误信息并一键“复制详情”，便于反馈问题；同时针对 GEO 数据库等常见配置错误补充了智能排查提示。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **日志策略简化**：移除可配置的“最大日志条目数”设置，应用内 Logs 面板改用固定 5,000 条视窗；磁盘日志体积统一交由基于大小的滚动归档管理，配置项更精简。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **UI 主题统一**：将菜单栏界面收敛到统一的主题常量与布局 token，使用系统原生配色替代自定义主题色，字号对齐 macOS HIG，整体观感更一致、维护成本更低。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **日志文件无限膨胀** (#78)：修复磁盘日志文件持续增长无上限的问题；现在采用基于大小的滚动归档（单文件超过 10MB 即滚动，最多保留 5 份历史），避免日志占满磁盘。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **软链接配置处理修正**：修复软链接配置文件不出现在配置列表、内核工作目录被错误指向链接目标父目录、以及外部编辑无法触发变更检测的问题；现在按解析后的目标类型列出配置，并以配置自身所在目录作为工作目录。

---

## v0.2.7

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.2.7-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新集中在 **日志管理、订阅配置验证、配置文件软链接支持与 macOS 26.5.1 兼容性修复**：新增可配置的日志容量设置，默认无限制，用户可根据需要选择 1K 到 50K 条限制；订阅更新现在会验证配置内容，拒绝过期提示等非法内容，避免内核崩溃和日志爆炸；配置目录支持软链接指向外部配置文件，方便跨设备同步；同时修复 macOS 26.5.1+ 菜单栏图标不可见的问题，并优化菜单栏显示逻辑。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **可配置的日志容量**：在 System 设置页面新增"最大日志条目数"选项，默认无限制，可选择 1,000 / 5,000 / 10,000 / 20,000 / 50,000 条限制，替代原有硬编码的 200 条上限。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **订阅配置内容验证** (#80)：订阅更新时会验证返回内容是否为合法的 Clash 配置，拒绝纯文本提示、HTML 页面等非法内容，防止错误配置覆盖导致内核 reload 失败和日志风暴。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **配置文件软链接支持** (#74)：配置目录现在支持软链接（symlink）指向外部配置文件，方便使用 mackup 等工具进行跨设备配置同步，兼容其他 Clash 客户端的使用习惯。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **菜单栏行为优化**：改进菜单栏打开/关闭时的状态清理逻辑，避免代理组信息在重新打开时闪烁；停止内核时清除代理展示状态，避免停止后仍显示过期信息。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **远程机器状态管理**：优化远程机器验证会话的失效处理，在切换或断开时正确清理验证状态。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **macOS 26.5.1+ 菜单栏图标不可见** (#82)：修复在 macOS 26.5.1 及更高版本上菜单栏图标无法显示的问题；通过设置透明占位图片确保 ControlCenter 识别 status item 有内容并正确渲染。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **订阅过期导致日志爆炸** (#80)：修复订阅过期后服务器返回错误提示文本被当作配置写入，导致内核反复 reload 失败、触发 TUN 句柄错误、CPU 占用 100% 和日志文件在短时间内膨胀到数十 GB 的问题。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **配置软链接无法识别** (#74)：修复配置目录中的软链接文件无法被识别为有效配置的问题；现在安全检查会验证软链接本身是否在安全目录内，而不是解析到真实路径进行检查。

---

## v0.2.6

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.2.6-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新集中在 **菜单栏窗口固定、Proxy 页面操作密度与流量曲线显示稳定性**：Header 新增固定按钮，可让主窗口在切换应用或点击外部时继续保持显示；Proxy Providers 区域支持折叠并记住状态，代理组标题也补上了快捷延迟测试入口；同时流量 Sparkline 改为固定 60 点滑动窗口，避免短序列被拉满整段宽度导致趋势判断失真。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **菜单栏窗口固定模式**：Header 新增固定 / 取消固定按钮；固定后主窗口会保留在所有 Space 中，并且点击外部区域不会自动关闭，适合需要持续观察代理状态、连接列表或日志的场景。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **Proxy Providers 折叠控制**：Proxy 页面中的 Providers 区域新增展开 / 折叠按钮，并通过本地偏好保存折叠状态，订阅较多时可以减少页面占用。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **代理组快捷延迟测试**：代理组弹出面板标题区新增延迟测试按钮，可以直接对当前代理组触发测速，不必再进入更深层级寻找操作。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **流量曲线固定窗口**：状态栏流量 Sparkline 改为固定 60 点滑动窗口，最新数据从右侧推进，历史点按固定间距保留，短数据序列不再被强行铺满整个图表。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **流量面积填充对齐真实数据**：Sparkline 面积闭合改为使用首尾真实数据点的横坐标，避免数据不足时填充区域延伸到不存在的时间段。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **本地化文案补齐**：补充展开、折叠、固定和取消固定的中英文文案，让新增控件的无障碍标签与悬停提示保持一致。

---

## v0.2.5

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.2.5-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新集中在 **Connections 页面偏好持久化与 Mac 休眠唤醒后的 TUN 句柄失效问题**：连接列表现在会记住传输协议过滤器和排序方式，重新打开菜单或重启应用后不再回到默认视图；同时修正 Mac 休眠断网触发停服时的 TUN 运行态关闭顺序，先关闭运行中的 TUN 再停止内核，避免唤醒后 Mihomo 继续读取已被 macOS 释放的旧 TUN / UDP Socket 句柄并刷出 `socket operation on non-socket` 错误。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **Connections 过滤与排序偏好持久化**：Connections 页面会保存传输协议过滤器和排序选项；用户重新打开菜单或重启应用后，会自动恢复上次选择的连接列表视图。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **Connections 偏好恢复容错**：读取到失效的过滤或排序配置时会回退到默认值并写回，避免旧配置或异常值导致连接列表状态不可预期。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **休眠唤醒后 Mihomo 旧句柄刷屏**：修复 Mac 进入休眠后网络连接被系统断开、TUN 虚拟网卡或 UDP Socket 句柄在内核层面失效，但 Mihomo 唤醒后仍尝试读取旧句柄导致 `socket operation on non-socket` 错误持续刷屏的问题；现在断网停服会先尝试关闭 TUN 运行态，再进入内核停止流程。

---

## v0.2.4

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.2.4-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新集中修复了 **断网场景下的 WebSocket 重连风暴**：网络断开后会立即取消所有流轮询，并在流协调器的重连判定中加入离线保护，避免 mihomo 在无效连接上持续读写触发日志风暴；同时整理了菜单栏视图的代码结构，提升可读性与后续维护效率。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **暂无内容**：当前版本未新增独立功能项，更新重点为稳定性与代码质量修复。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **菜单栏视图代码整理**：拆分过长表达式与链式调用，在状态变化回调中直接使用新值，统一布局与阴影参数格式，提升代码可读性与后续维护效率。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **断网时 WebSocket 重连风暴**：修复网络断开后 WebSocket 轮询未及时取消的问题，现在断网后会立即停止所有流请求，避免 mihomo 在无效文件描述符上持续读写触发日志风暴。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **断网期间竞态重连**：在流协调器重连判定中加入离线状态保护，防止断网期间多条竞态重连路径与网络管理停服流程互相干扰。

---

## v0.2.3

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.2.3-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新主要围绕 **Wi-Fi 场景下的配置自动切换、控制器 WebUI 直达、系统代理绕过规则与状态一致性** 展开：现在可以在 Proxy 菜单开启基于当前 Wi-Fi（SSID）的配置自动切换，并把当前网络直接绑定到指定配置；Header 也新增了一键打开控制器 WebUI 的入口，若配置中声明了 `external-ui-url` / `external-ui-name` 会优先打开对应界面，否则也会自动回退到可直接使用的 MetaCubeXD 初始化链接；同时，System 页面新增本地系统代理绕过规则管理，支持编辑、恢复默认并在系统代理重应用时持续保留。除此之外，本次还补上了 `GLOBAL` 代理组在不同模式下的显示一致性、系统代理 Helper 的预热/校验/恢复链路，以及 WebUI 链接跟随控制端变化同步更新等一批细节修复。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **SSID 配置自动切换**：在 Proxy 快捷菜单中新增 Wi-Fi 自动切换开关；开启后可以通过配置文件右键菜单直接绑定当前 Wi-Fi（SSID）到指定配置，绑定规则会持久保存，切换网络后会自动命中并切换到对应配置。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **SSID 绑定可视化与结果反馈**：配置列表项会展示已绑定 Wi-Fi 的 badge，并在右键菜单中提供绑定当前 Wi-Fi、解绑当前 Wi-Fi 与按条目解绑已绑定 Wi-Fi 等操作；当策略真正命中并完成配置切换后，状态栏会显示短暂横幅反馈，确认本次切换来自哪个 Wi-Fi、切到了哪个配置。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **控制器 WebUI 直达入口**：Header 新增一键打开 WebUI 的快捷按钮；如果当前配置声明了 `external-ui-url` / `external-ui-name`，会优先打开控制器实际配置的 WebUI 路径，不再要求用户自己手动拼 URL。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **控制器模式下的 WebUI 回退能力**：对于只有 `external-controller` / `secret`、但没有内置 UI 路径的控制器场景，现在也会自动生成可直接使用的 MetaCubeXD 初始化链接，本地或远程控制端场景下都更容易直接进入管理界面。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **系统代理绕过规则管理**：在 System 页面新增 macOS 系统代理绕过列表，支持新增、编辑、删除、保存与恢复默认例外项；这些规则会写入系统代理绕过域名/网段列表，适合保留 `localhost`、局域网网段或自定义直连域名。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **SSID 权限与状态提示**：开启 Wi-Fi 自动切换后，菜单会更明确地展示当前 Wi-Fi 名称或授权状态；首次使用时会主动走权限申请链路，未授权、未连接 Wi-Fi 或命中缺失配置时也会给出更直接的提示与日志反馈，减少“开了但不知道为什么没生效”的困惑。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **设置页交互收敛**：将“代理绕过”收纳进可展开区域，并加入规则数量提示、展开/收起动画和更精简的文案；在远程控制端场景下，也会明确标注该区域属于“本地”系统设置，减少误以为会同步到远端机器的情况。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **日志保真度提升**：应用内日志改为保留更完整的原始消息内容，并统一时间格式化逻辑；复制整条日志或复制原始消息时会更接近真实输出，对于排查 Mihomo 与 ClashBar 自身问题都更直接。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **控制器地址与 WebUI 同步**：当 `external-controller`、`secret`、`external-ui-url` 或 `external-ui-name` 发生变化时，WebUI 入口会跟着刷新；本地配置切换、远程目标切换和轮询刷新后的控制端地址都会尽量保持一致。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **系统代理 Helper 健康检查**：围绕系统代理 Helper 增补后台项目授权、进程运行状态、签名/安装位置校验与失败原因透传，在遇到 Helper 未注册、未启动、未获批准或打包环境不正确时，界面与日志会给出更具体的诊断信息。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **工程与状态流整理**：围绕 `AppViewModel` 重整应用生命周期、配置、轮询、流式更新、日志、系统代理和持久化链路，并补上更清晰的 stores / services / use cases 划分，为后续继续叠加远程控制、自动化和状态同步功能打下更稳基础。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **首次启用 SSID 自动切换**：修复首次开启 Wi-Fi 自动切换时权限请求链路可能漏掉、导致功能看起来已经打开但实际上拿不到当前 SSID 的问题。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **失效 SSID 绑定清理**：修复 Wi-Fi 绑定规则在配置文件被删除、移动或不再可用后仍继续保留的情况，现应用会在初始化时清理无效绑定，避免策略反复命中不存在的配置。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **WebUI 链接陈旧**：修复切换配置、切换本地/远程控制端或刷新运行时配置后，WebUI 入口仍可能指向旧控制器地址或旧 UI 路径的问题。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **`GLOBAL` 代理组显示错误**：修复在 Rule / Direct 等非 Global 模式下，Proxy 列表中仍可能显示 `GLOBAL` 分组的问题；现在只有在真正处于 Global 模式时才会展示，并且模式切换后会立即刷新列表与延迟探测范围。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **系统代理绕过项丢失**：修复系统代理重新应用、启动校验或一致性修复过程中，自定义代理绕过规则容易被覆盖或遗漏的问题，确保本地例外项会一并写回 macOS。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **系统代理启动一致性**：增强应用启动、回到前台和系统代理已开启场景下的 Helper 预热、注册与配置校验流程，减少“开关仍是开的，但系统代理实际上没生效”或目标地址已变更却未及时修正的情况。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **Helper 恢复链路与错误提示**：修复系统代理 Helper 在未放入“应用程序”目录、后台项目未允许、签名不匹配、连接失败或启动超时等场景下反馈不够直观的问题，让恢复路径和失败原因都更清楚。

## v0.2.2

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.2.2-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新主要围绕 **远程配置订阅、Proxy 节点延迟探测与远程目标状态一致性** 展开：现在可以把远程配置当作订阅来管理，支持自动更新、手动刷新、复制订阅链接与删除清理；Proxy 页面补上节点级延迟测试和更明确的终端代理命令目标；同时重做远程机器管理面板，并修复远程切换后的速率显示、离线切换保护和核心模式持久化等问题。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **远程订阅配置管理**：新增远程配置订阅元数据管理，导入 URL 时可设置自动更新与更新间隔，并支持按项刷新、批量刷新、复制订阅链接和删除时同步清理订阅信息。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **节点级延迟测试**：在 Proxy Group 的节点列表中新增单节点延迟测试，切换前可以直接比较具体节点的实时延迟表现。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **远程机器管理器重做**：重构远程机器管理面板与编辑器，补上本地/远程分区、连接预览和更直接的切换反馈，管理多控制端时更清晰。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **远程目标状态可视化**：Header、配置切换菜单和 System Proxy 行会更明确地展示当前本地/远程目标、订阅刷新状态以及下次自动更新时间，减少跨目标操作时的混淆。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **终端代理命令导出**：复制终端代理命令时可分别选择本地 `127.0.0.1` 或当前控制端地址；在 `allow-lan` 打开且控制器绑定到 `0.0.0.0` / `localhost` 时，也会尽量解析当前设备 IPv4，导出的命令更可用。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **远程切换速率显示**：修复本地/远程目标切换后状态栏速率文本可能不更新的问题，避免远程目标实际可用但界面仍显示已停止。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **离线远程切换保护**：修复远程机器离线时仍可能被切换或导出错误代理地址的问题，降低误操作风险。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **核心模式持久化**：修复 Settings 快照未保存当前 Core Mode 的问题，减少重启、切换配置或同步后模式状态不一致的情况。

## v0.2.1

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.2.1-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新主要围绕 **远程机器管理、菜单栏交互重构与系统代理恢复链路** 展开：新增远程控制端管理与本地/远程快速切换，Proxy、Rules、Connections、Logs、System 等页面会围绕当前目标自动切换；同时重做顶部模式/标签分段控件、代理详情与连接列表排版，并加强系统代理 Helper 的健康检查、恢复与提示，让多端点场景下的操作更清晰、状态更可信。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **远程机器管理**：在菜单栏中新增远程机器管理面板，支持添加、编辑、删除远程控制端，并可在本地 Mihomo 与远程机器之间快速切换。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **远程目标感知视图**：顶部 Header 会显示当前连接目标与连通状态，Proxy、Logs、Connections、System 页面也会围绕当前目标自动刷新，多控制端场景下不容易混淆。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **远程场景只读保护**：连接远程机器时，涉及本地应用或仅应作用于本地内核的设置会明确标注为只读或本地生效，减少误操作风险。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **菜单栏分段控件重做**：顶部模式切换与标签栏改为自定义分段控件，选中态、悬停反馈和整体层次更统一，菜单栏交互更贴近原生体验。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **代理与概览展示**：重新整理 Proxy 页的流量概览、快捷操作、Provider/Group 行信息和节点类型展示，查看节点状态、切换配置与复制代理命令时更直观。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **连接与日志信息密度**：Connections 页补充过滤、排序、链路与流量摘要展示；Logs、Rules、System 页的列表与卡片布局也同步细化，在固定宽度菜单栏里能承载更多信息。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **系统代理状态可视化**：系统代理入口现在会同时展示后台项目授权、Helper 进程与当前生效地址等状态，定位问题和确认代理指向都更直接。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **工程结构与构建链路**：将应用进一步整理为 App / Session / Domain / Infrastructure / Features 等分层，并补充 beta DMG 预发布流程、二进制瘦身和打包优化，为后续迭代与分发打下更稳的基础。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **系统代理恢复链路**：修复系统代理在启动、唤醒或切换场景下可能出现“开关已开但系统未生效”的问题，必要时会自动补齐配置并刷新真实状态。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **Helper 自恢复与预热**：修复系统代理 Helper 可能未及时拉起、注册状态失效或连接超时的问题，应用激活时会主动预热，并在连接失败后尝试恢复。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **授权与安装提示**：针对未放入“应用程序”目录、后台项目未允许、Helper 未注册或签名异常等场景补充更明确的错误提示，减少“打不开系统代理但不知道原因”的情况。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **远程切换状态一致性**：修复本地/远程目标切换时系统代理、快捷操作和页面状态可能不同步的问题，避免显示目标与实际控制端不一致。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **远程场景快捷操作适配**：修复复制终端代理命令、TUN/System Proxy 等快捷操作在远程使用场景下的适配问题，降低误用本地配置的风险。

## v0.2.0

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.2.0-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新主要聚焦在 **菜单栏交互稳定性与性能修复**：重点解决代理分组悬停时 CPU 异常飙高、Popover 悬停判定不稳、System 页面提示条布局跳动，以及 TUN 与系统代理状态在恢复场景下不同步的问题；同时继续优化活动数据缓存和界面细节，让整体菜单栏体验更顺滑。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **暂无内容**：当前版本未新增独立功能项，更新重点为稳定性、性能与交互体验修复。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **活动数据缓存**：为 Activity 页和菜单栏相关派生数据增加缓存与预计算，减少列表刷新和统计展示时的额外开销。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **实时连接状态处理**：整理实时连接与 WebSocket 数据流处理逻辑，降低 `AppState` 与页面刷新逻辑的耦合，提升 Activity、Proxy、Rules 等页面的刷新稳定性。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **菜单栏视觉打磨**：继续细化菜单栏界面的间距、标题区、Sparkline 和 System 页展示细节，整体观感更统一。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **代理分组悬停高占用**：修复鼠标悬停代理分组时可能触发 CPU 占用飙升的问题，显著减轻卡顿与发热。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **Popover 悬停稳定性**：修复附着式 Popover 在鼠标移动过程中的悬停判定不稳定问题，减少误闪动和意外收起。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **System 页布局跳动**：修复反馈提示条出现或消失时导致的 System 页面布局偏移问题。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **TUN 状态同步**：修复持久化的 TUN 开关状态与真实运行状态可能不一致的问题，避免界面显示和实际状态脱节。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **系统代理恢复竞态**：增强 Helper 恢复阶段的容错处理，减少系统代理状态恢复过程中的偶发异常。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **Fallback 分组排序**：修复 Fallback 代理组在刷新后的排序不稳定问题，让列表顺序更可预期。

## v0.1.9

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.1.9-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新集中修正了 **状态栏显示稳定性**：速度文本改为模板图像渲染，减少频繁重绘；同时修复状态栏宽度与弹出面板高度在切换场景下容易抖动、跳变的问题，让菜单栏体验更稳。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **模板化速度文本渲染**：状态栏上下行速率文本改为缓存模板图像渲染，保留系统原生的高亮/变暗行为，同时减少文本逐帧绘制开销。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **状态栏渲染路径**：整理状态栏显示刷新与渲染辅助逻辑，宽度计算与运行态图标切换更直接，后续维护成本更低。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **Popover 尺寸跟随**：菜单弹出面板改为使用标准边界尺寸，并更及时响应高度变化，减少内容变化后的尺寸滞后。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **状态栏宽度抖动**：修复状态栏在图标/速率模式切换时宽度容易波动的问题，显示更稳定。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **弹出面板跳变**：修复菜单栏弹出面板在不同屏幕参数和内容高度变化下尺寸不稳定的问题，避免打开后出现跳一下的体验。

## v0.1.8

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.1.8-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新集中在 **代理页面体验提升**：新增 Proxy Group 排序切换（延迟排序 / 原始顺序），重新设计了代理订阅行的信息展示；同时修复了多显示器下状态栏图标不跟随系统变暗的问题，并加固了 Helper XPC 认证安全性。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **代理组排序切换**：在 Proxy 页面工具栏新增排序切换，可在延迟排序与默认节点顺序之间切换，同时仍遵循隐藏不可用节点的过滤规则。
- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **状态栏运行状态图标**：更新品牌图标资源，状态栏图标区分运行（Running）与休眠（Sleeping）两种状态。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **订阅信息重设计**：重新设计代理订阅（Proxy Provider）行，直接展示更新时间、刷新状态、到期信息和用量进度，信息一目了然。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **Provider 状态精简**：移除 Provider 节点级别的延迟、测试、展开等冗余状态追踪，保持订阅行聚焦于摘要信息，减少不必要的内存占用。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **状态栏图标变暗**：为状态栏图标启用 `isTemplate` 模式，修复多显示器切换焦点时图标不跟随系统自动变暗的问题，行为与系统电池、Wi-Fi 图标保持一致。
- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **Helper XPC 认证**：XPC 认证改为基于代码签名要求（Code Signing Requirement），替代原有的 PID 签名校验方式，提升安全性与可靠性。

---

## v0.1.7

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.1.7-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新重点补上了 **系统代理状态恢复** 这块一直该做但没做干净的事情：重启应用后不再莫名掉代理；同时顺手把 `System` 页快捷键和启动后的分组延迟探测补齐，让常用操作更顺手。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **系统页快捷键**：新增 `Command + ,` 快捷键，支持从菜单命令快速切换到 `System` 页面，更符合 macOS 用户习惯。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **启动延迟探测**：内核启动完成后会自动触发 Proxy Group 延迟测试，用户打开面板时能更快看到各组节点状态。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **退出清理流程**：应用退出时会主动清理系统代理，减少异常退出后系统仍残留无效代理状态的情况。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **系统代理恢复**：修复 ClashBar 重新启动后系统代理状态丢失的问题；如果退出前已开启代理，应用恢复运行后会自动按上次状态恢复。

## v0.1.6

![macOS](https://img.shields.io/badge/macOS-Supported-000000?style=flat-square&logo=apple) ![Version](https://img.shields.io/badge/Release-v0.1.6-10B981?style=flat-square) ![Core](https://img.shields.io/badge/Core-Mihomo-6366f1?style=flat-square)

> 本次更新重点把 **Mihomo 内核升级** 直接做进了菜单栏底部，运行中的用户无需再手动折腾；同时补齐了升级结果反馈、版本刷新与新版检测时机，减少“点了没反应”和版本信息滞后的问题。

### 📝 更新日志 (Changelog)

**✨ 新增功能 (New Features)**

- ![Feature](https://img.shields.io/badge/Feature-10B981?style=flat-square) **内核一键升级**：在菜单栏底部新增 Mihomo 内核升级入口，支持在运行中直接检查并执行升级操作。

**🚀 优化改进 (Improvements)**

- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **升级反馈**：为内核升级补充进行中、成功、已是最新版、失败等明确状态提示，并同步写入日志，减少黑盒体验。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **版本同步**：升级完成后自动刷新内核版本号，底部显示的 Mihomo 版本会尽快与实际运行版本保持一致。
- ![Optimize](https://img.shields.io/badge/Optimize-3B82F6?style=flat-square) **版本检查时机**：应用新版检测改为在面板展开时刷新，避免后台无效轮询，同时保证用户打开菜单时能看到最新版本提示。

**🐞 修复问题 (Bug Fixes)**

- ![Fix](https://img.shields.io/badge/Fix-EF4444?style=flat-square) **升级响应兼容性**：兼容 Mihomo `/upgrade` 接口的多种响应与错误文案，正确识别“已是最新版”场景，避免把正常结果误判为失败。
