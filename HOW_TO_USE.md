# 📖 How to Use DropBasket

> **Complete User Guide for DropBasket & AeroSpace**  
> Author: [lalitaalaalitah](https://github.com/lalitaalaalitah)  
> Website: [https://www.lalitaalaalitah.com](https://www.lalitaalaalitah.com)  
> GitHub Profile: [https://github.com/lalitaalaalitah](https://github.com/lalitaalaalitah)  
> Version: `2.0.0` • Styled with **Catppuccin Mocha**

---

## 🚀 Quick Start Guide

> 📖 **Nix Users:** For declarative Nix-Darwin, Home Manager, and flake setup, see [NIX_INSTALLATION.md](file:///Volumes/Cablet_WD_2TB_20251206/05_Development/Github/30_Applications/DropBasket/NIX_INSTALLATION.md).

### 1. Launching DropBasket

DropBasket is designed to run automatically in the background as an interactive macOS **LaunchAgent background service**:
- **Automatic Service:** Installed to `~/Library/LaunchAgents/com.lalitaalaalitah.DropBasket.plist`. It starts automatically when you log in and keeps running without requiring any terminal to stay open.
- **Application:** Launch `DropBasket` from `~/Applications` or Spotlight.
- **Terminal:**
  ```bash
  dropbasket
  ```
- **Nix Flake:**
  ```bash
  nix run github:lalitaalaalitah/DropBasket
  ```

If DropBasket is already running in the background, typing `dropbasket` will immediately bring the floating basket directly to your cursor!

---

## 🎯 The Effortless Drop Workflow

### Step 1: Select & Start Dragging
Select files in Finder, Safari, or any app, and begin dragging them.

### Step 2: Gentle Wrist Shake
- While holding the left mouse button, **gently flick your wrist back and forth**.
- Thanks to the omnidirectional vector kinematics engine, any natural flick—horizontal, diagonal, vertical, or a slight wiggle—instantly triggers summon with zero diagonal blindness or sensor jitter stutter.
- **Notice the positioning:** DropBasket appears **directly centered under your cursor**.

### Step 3: Zero-Movement Drop (Copy vs ⌘ Move)
- **Standard Copy:** Simply release the left mouse button right where you are. The files drop into the basket.
- **Cmd+Drop for Move:** Hold down the **`⌘` (Command)** key as you release the mouse button. The drop border turns Catppuccin Peach (`#fab387`), and the files are tagged for a **Move** operation (`[⌘ MOVE]`).

### Step 4: Inspect Rich File Metadata
Once dropped, each file in the basket displays:
* **Icon & Extension Pill:** 42x42 high-res system icon with a mono-spaced badge (`[PDF]`, `[PNG]`, `[SWIFT]`, `[DIR]`).
* **File Name:** Full legible name in Catppuccin Text (`#cdd6f4`).
* **Kind & Size:** Detailed localized type (e.g. `Portable Document Format • 14.2 MB`) in Catppuccin Subtext0 (`#a6adc8`).
* **Directory & Modification Date:** Parent folder and human-friendly date (`📁 in Downloads • Today, 4:30 PM`) in Catppuccin Overlay1 (`#7f849c`).
* **Mode Badge:** Clickable `[COPY]` (Teal) or `[⌘ MOVE]` (Peach) pill to toggle between Copy and Move at any time.

### Step 5: Switch AeroSpace Workspaces
- Press your AeroSpace workspace shortcut (e.g. `Alt+2`, `Alt+f`, `Alt+v`).
- **DropBasket stays pinned on top of all windows and workspaces.** It uses `level = .popUpMenu` and `hidesOnDeactivate = false`, so it will never disappear or hide when switching spaces or activating other apps.

### Step 6: Transfer Out (or Delete / Archive)
- **Individual File:** Click and drag any file row directly into Finder, VSCode, Slack, or Terminal.
- **All Files at Once:** Click and drag the **`📦 Drag All`** button in the header.
- **Clipboard:** Click **`📋`** to copy files, switch to your target folder, and press `Cmd+V`.
- **Move to Predefined Folder:** Click **`📁 → <Folder>`** in the footer (default `~/Pictures/Screenshots`) to move all basket items there in one click without a dialog.
- **Move to... Folder:** Click **`Move to...`** in the footer to choose a folder dialog.
- **Move to Trash:** Click **`🗑`** on an individual row or **`🗑`** in the footer to move the file(s) to macOS Trash.

---

## 📸 Automatic Screenshot Integration

DropBasket automatically watches your macOS screenshot location (`com.apple.screencapture location`, defaulting to `~/Desktop`) for new screenshots and screen recordings:
1. Take a screenshot (`Cmd+Shift+3`, `Cmd+Shift+4`, or `Cmd+Shift+5`).
2. DropBasket detects the new capture, adds it to the basket (tagged as `⌘ MOVE`), and pops up near your cursor.
3. From the basket, you can immediately:
   - Drag it into an app or browser,
   - Click **`📁 → <Folder>`** to move it to your predefined folder (e.g. `~/Pictures/Screenshots`), or
   - Click **`🗑`** to send it to Trash.

Configure this in the Menu Bar under **📸 Screenshot Watch**:
- Toggle **Watch for New Screenshots** on/off.
- **Set Predefined Folder...** to pick your target directory.
- **Open Predefined Folder** in Finder.

---

## 🍸 Menu Bar Hint & Controls

The macOS menu bar displays a native 🧺 basket icon:
* **Empty Basket:** Shows clean template icon `🧺`.
* **Holding Files:** Displays live count hint `🧺 2` and detailed tooltip.
* **Click to Open Menu:**
  - `Show / Hide Floating Basket` (or press `Ctrl+Option+B`).
  - Active AeroSpace Workspace status.
  - Quick actions: Copy All, Collect Finder Selection, Clear.
  - **📸 Screenshot Watch** submenu (toggle watching, set/open predefined folder, move or trash basket files).
  - Drop mode settings (Copy vs Move) and Shake Sensitivity.

---

## 🛠️ Background Service Management (LaunchAgent)

DropBasket includes complete service lifecycle management so you never need to leave a terminal open:

```bash
# Check service and process status:
dropbasket service status

# Start or stop the service:
dropbasket service start
dropbasket service stop

# Restart the service:
dropbasket service restart

# Reinstall or remove the LaunchAgent plist:
dropbasket service install
dropbasket service uninstall
```

---

## 🎨 Catppuccin Mocha Visual Indicators

* **Teal (`#94e2d5`):** Standard Copy operations.
* **Peach (`#fab387`):** Command+Drop Move operations.
* **Mauve (`#cba6f7`):** Active drop target border and header title.
* **Sky (`#89dceb`):** AeroSpace workspace indicator (`[Space: a]`).
* **Blue (`#89b4fa`):** "Drag All" button and action highlights.
* **Red (`#f38ba8`):** Remove item and clear basket actions.

---

## 🎛️ Keyboard Shortcuts & Controls

| Shortcut / Action | Function |
| :--- | :--- |
| **Shake Cursor while Dragging** | Summon DropBasket directly under cursor |
| **Hold `⌘` while Dropping** | Trigger Move mode instead of default Copy |
| **Spacebar** | Quick Look preview for selected item |
| **Escape** | Dismiss / Hide basket |
| **Click `[COPY]` / `[⌘ MOVE]`** | Toggle individual item transfer mode |
| **`Ctrl + Option + B`** | Manually toggle basket visibility |

---

## 💻 CLI Commands for Terminal Users

```bash
# Check if running; summon basket if already active:
dropbasket

# Add files from terminal:
dropbasket add ~/Downloads/document.pdf

# List files and metadata in basket:
dropbasket list

# Check status and active AeroSpace workspace:
dropbasket status

# Show or hide:
dropbasket show
dropbasket hide

# Clear basket:
dropbasket clear

# Stop or restart daemon:
dropbasket stop
dropbasket restart
```

---

## 📞 Support & Community

* Author: **lalitaalaalitah**
* Website: [https://www.lalitaalaalitah.com](https://www.lalitaalaalitah.com)
* GitHub: [https://github.com/lalitaalaalitah](https://github.com/lalitaalaalitah)
