# DropBasket — Agent Context (`AGENTS.md`)

* **Author:** `lalitaalaalitah` | [Website](https://www.lalitaalaalitah.com) | [GitHub](https://github.com/lalitaalaalitah)
* **Current Version:** `2.0.0` (Swift 6, macOS 13+, AppKit/Cocoa, Catppuccin Mocha)

## 1. Universal Rules, Persona & Skills
- Follow `~/.gemini/GEMINI.md` (**Ponytail senior developer mode**: YAGNI, shortest working diff, zero unrequested abstractions).
- Version bumping: bump **MAJOR** for feature changes, **MINOR** for debugging/fixes only; update `CHANGELOG.md` and all versioned files (`default.nix`, `flake.nix`, `Makefile`, `Resources/Info.plist`, `Sources/DropBasket/{Metadata,CLI,DropBasket}.swift`, `Tests/DropBasketTests/DropBasketTests.swift`).
- Applicable skills:
  - `~/.gemini/config/skills/script-versioning-and-git/SKILL.md`
  - `~/.gemini/config/skills/nix-and-macos-infra/SKILL.md`

## 2. Repository Documentation
- [README.md](./README.md) — Overview, features, installation, CLI reference
- [HOW_TO_USE.md](./HOW_TO_USE.md) — User guide, screenshot integration, shortcuts
- [NIX_INSTALLATION.md](./NIX_INSTALLATION.md) — Nix Flake, Nix-Darwin, Home Manager setup
- [CHANGELOG.md](./CHANGELOG.md) — Release history

## 3. Architecture & Key Source Files (`Sources/DropBasket/`)
- `DropBasket.swift` / `AppDelegate.swift` — Entry point, single-instance IPC, Accessibility check, LaunchAgent accessory lifecycle
- `EventTapManager.swift` & `ShakeDetector.swift` — CGEventTap mouse-drag monitoring + 2D stroke-reversal shake kinematics + drag pasteboard file validation (text selection immunity)
- `ScreenshotWatcher.swift` — `DispatchSource` directory watcher on macOS screenshot location (`com.apple.screencapture location` or `~/Desktop`), matching screenshot prefixes and `kMDItemIsScreenCapture`
- `BasketModel.swift` & `Settings.swift` — Observable basket state (`copy`, `moveTo`, `moveToPredefinedDir`, `trash`, `trashAll`) and `UserDefaults` settings
- `BasketPanel.swift`, `BasketViewController.swift`, `BasketViews.swift` — Floating `NSPanel` (`.popUpMenuWindow`, `.canJoinAllSpaces`), Catppuccin UI, `DraggableAllButton` (`FlippedView` + `NSDraggingSource` with `mouseDownCanMoveWindow = false`), `BasketItemRowView`
- `MenuBarController.swift`, `IPCService.swift`, `CLI.swift`, `ServiceManager.swift`, `AeroSpaceHelper.swift`, `FinderHelper.swift`, `QuickLookController.swift`

## 4. Build, Verification & Guardrails
- **Run unit tests:** `swift test` (Swift Testing framework in `Tests/DropBasketTests/DropBasketTests.swift`)
- **Nix build:** `git add -A` first (flakes only read tracked files), then `nix build .#dropbasket --print-build-logs`
- **Nix SwiftPM flags:** Keep `--config-path`, `--security-path`, `--cache-path` in `default.nix` and `flake.nix`, plus `NIX_CC_WRAPPER_SUPPRESS_TARGET_WARNING = "1"` and `MACOSX_DEPLOYMENT_TARGET = "13.0"` to avoid `/var/empty` and `cc-wrapper` warnings.
- **Cocoa Dragging Guardrail:** Never subclass `NSButton` for drag-out sources (`NSButtonCell` swallows `mouseDragged` in a modal tracking loop). Always use a `FlippedView` (`NSView` + `NSDraggingSource`) with `mouseDownCanMoveWindow = false`.
- **Git:** Commit verified changes locally; leave `git push` to the user unless explicitly requested.
