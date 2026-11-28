# Repository Guidelines

MihoBar is a native macOS menu-bar network client built with SwiftUI, AppKit, and SwiftPM; its main source target lives under `Sources/ClashBar/`.

## Project Structure & Module Organization

- `Sources/ClashBar/`: application code. `App/` contains entry points; `Models/`, `Services/`, `ViewModels/`, and `Views/` follow main responsibilities. Shared helpers live in `Core/`.
- `Sources/ClashBar/Resources/`: assets, config templates, and `zh-Hans` / `en` localization files.
- `Sources/ProxyHelper/`: privileged helper daemon (`com.mihobar.helper`) and its launchd plist.
- `Sources/ProxyHelperShared/`: types shared by the app and helper.
- `Scripts/`: preprocessing, app packaging, DMG creation, and release-note generation.
- `docs/`: separate Fumadocs/Next.js documentation site.
- No `Tests/` target exists yet. Ignored build outputs belong in `.build/` and `dist/`.

## Build, Test, and Development Commands

Requires macOS 13+ and Xcode/Swift 6.2+.

```sh
swift build                         # Debug compile of SwiftPM targets
make build                          # Package dist/MihoBar.app without bundled core
make build WITH_CORE=1              # Package dist/MihoBar.app with bundled core
make dist WITH_CORE=1               # Produce app, DMG, and SHA-256 checksum
make format                         # Run SwiftFormat, then SwiftLint
cd docs && pnpm install && pnpm dev # Run the documentation site
```

## Coding Style & Naming Conventions

- Use 4-space indentation, LF line endings, and a 120-character line limit.
- Name types and Swift files in `PascalCase`; use `camelCase` for members. Split large types with `Type+Feature.swift`.
- Follow Swift 6.2 concurrency rules and keep explicit `self` where required.
- Add user-facing text to both `Localizable.strings` (`zh-Hans` and `en`) instead of hard-coding strings.
- Run `make format` before submitting; configuration lives in `.swiftformat` and `.swiftlint.yml`.

## Public Docs & Branding Rules

- Keep public-facing content (`README.md`, `CHANGELOG.md`, GitHub Release notes, repository metadata, and Homebrew Cask descriptions) focused strictly on **MihoBar**.
- Do not include screenshots, upstream jump links, or third-party core / legacy brand names in public-facing documentation or release metadata.

## Testing Guidelines

There is no test target or coverage requirement. Use `swift build` or `make build` as the minimum compile check, then manually exercise affected menu-bar, proxy, helper, and configuration flows. Do not auto-launch the built app after compiling or packaging unless explicitly requested. When adding tests, create `Tests/<Target>Tests/`, name files `<Type>Tests.swift`, and run `swift test`. Test privileged-helper and system-proxy changes with a packaged app in `/Applications`.

## Release & Distribution Guidelines

- Build the full 4-package release matrix with an explicit `APP_VERSION=<x.y.z>`:
  - `arm64` with `WITH_CORE=1 DMG_SUFFIX=apple-silicon` and `WITH_CORE=0 DMG_SUFFIX=apple-silicon-no-core`
  - `x86_64` with `WITH_CORE=1 DMG_SUFFIX=intel` and `WITH_CORE=0 DMG_SUFFIX=intel-no-core`
  - `DMG_SUFFIX` takes no leading dash; the DMG script inserts it (`MihoBar-<version>-<suffix>.dmg`).
- Publish GitHub Releases to `kingcanfish/MihoBar` with all 4 `.dmg` files and their `.dmg.sha256` checksums, using `Scripts/generate_release_notes.sh`.
- Update Homebrew Cask `Casks/mihobar.rb` in `kingcanfish/homebrew-tap` with matching version and SHA-256 checksums.

## Commit & Pull Request Guidelines

Follow the [Conventional Commits](https://www.conventionalcommits.org/) specification:

```text
<type>(<optional scope>): <concise Chinese subject>

[optional body]

[optional footer(s)]
```

- **Allowed types**:
  - `feat`: new user-facing feature
  - `fix`: bug fix
  - `refactor`: code restructuring without behavior change
  - `perf`: performance optimization
  - `style`: formatting or lint-only changes
  - `docs`: documentation, changelog, or guidelines updates
  - `build`: build system, Makefile, SwiftPM, or packaging script changes
  - `ci`: GitHub Actions or automation workflow changes
  - `chore`: maintenance tasks and miscellaneous updates
  - `test`: adding or updating tests
  - `revert`: reverting a previous commit
- **Rules**:
  - Use lowercase `type` and optional `scope` (e.g., `proxy`, `popover`, `helper`, `config`, `release`).
  - Keep the subject concise in Chinese without a trailing period; keep each commit scoped to one logical change.
  - Mark breaking changes with `!` after `<type>(<scope>)` and/or a `BREAKING CHANGE:` footer.
  - Examples: `feat(popover): 支持节点协议栈双行展示`, `fix(config): 修复本地配置启动失败`, `docs: 更新 README 与发布说明`.

No PR template is configured. Include a concise summary, linked issue, and verification commands/results. Redact server addresses, credentials, and logs; never commit runtime data or local configuration.

## Security & Configuration Tips

Do not commit `.build/`, `dist/`, downloaded core binaries, or data from `~/Library/Application Support/mihobar`. System-proxy and TUN changes require the privileged helper; avoid destructive global-network changes while testing.
