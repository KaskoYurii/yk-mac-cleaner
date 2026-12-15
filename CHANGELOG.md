# Changelog

## 1.2.1 — 2026-12-15

### Fixed
- Full Disk Access help now matches macOS 27.3, where you add YK Cleaner with **+** and click
  **Bypass System Protections** (not **Choose Folders**), then quit and reopen the app.

### Note
- After updating, macOS may treat YK Cleaner as a new app. If Trash shows Locked, remove
  YK Cleaner from Full Disk Access and add it again.

## 1.2.0 — 2026-12-12

### New
- Cleaner: **Web App Caches** — caches of Chromium/Electron apps (Notion, Slack, VS Code,
  Discord …) kept in ~/Library/Application Support. Only folders with known cache names
  (Cache, Code Cache, GPUCache, CacheStorage …) are offered; logins and app data stay.
- Developer Caches now include the Yarn cache (~/.yarn/berry/cache).
- Apps: an app installed in its own folder (e.g. World of Warcraft, Adobe apps) is uninstalled
  with that whole folder, not only the .app inside it.

### Fixed
- Apps nested two folders deep in /Applications (e.g. World of Warcraft) are now listed.

## 1.1.1 — 2026-11-05

### Fixed
- System Caches / System Logs no longer ask for your administrator password on every clean
  when the only items left are ones macOS protects and won't let anyone delete. Those items
  are skipped when scanning, and anything a clean with your password couldn't remove is
  not offered again.

## 1.1.0 — 2026-11-05

### New
- Auto clean: clean the areas ticked in Cleaner every N hours or days. By default it asks first;
  turn that off to clean without asking (areas that need an administrator password are then skipped).
  A run missed while the app was closed happens on the next launch.
- Settings window (⌘,) with Launch at login, Auto Clean, and an About section showing the version.
- Check for Updates… (app menu, menu bar icon and Settings) looks for a newer release on GitHub
  and links to its download page.
- Menu bar icon: closing the window keeps YK Cleaner running there, so auto clean keeps working.
  The Dock icon only shows while the window is open. At login it starts hidden in the menu bar.

### Fixed
- Builds with the latest Command Line Tools (SDK 27).

## 1.0.1 — 2026-11-04

### Fixed
- Clean, Review, Done, Select All and Scan Again buttons (and Uninstall / Show in Finder in Apps)
  did nothing when clicked on macOS 26. They now use the system glass button styles.

### Improved
- Apps: placeholder rows while apps are found, a progress bar while sizes are measured,
  animated sizes, and a smooth reorder when measuring finishes.
- Apps: selecting an app builds its details in with a short staggered animation.
- Locked areas (e.g. Trash) now explain how to grant Full Disk Access before opening
  System Settings, and YK Cleaner checks again when you come back.

### Note
- Builds are not notarized. After updating, you may need to turn YK Cleaner off and on again
  in Privacy & Security › Full Disk Access.

## 1.0.0 — 2026-11-04

First release.

### Cleaner
- Scans Trash, app caches, logs & crash reports, Xcode junk, developer caches, old temp files,
  and (admin) system caches and logs; shows size per area.
- Include/skip areas or individual files; details panel with Quick Look (Space).
- Permanent cleaning with confirmation; result shown inline.

### Apps
- Lists installed apps with size, data size and last-opened date; search and sort.
- Finds leftovers in `~/Library` by bundle ID (name-only matches start unticked).
- Uninstall or remove data only — items go to the Trash; admin-installed apps via Finder.

### Interface
- Liquid Glass design on macOS 26 (material fallback on 14–15), morphing action buttons.
- Menu commands and keyboard shortcuts for every action; VoiceOver labels; Reduce Motion support.
