<!--
SPDX-FileCopyrightText: none
SPDX-License-Identifier: CC0-1.0
-->
# Changelog

## 0.4.0

Zirq 0.4.0 adds keyboard shortcuts for launch presets, more control over fonts and colors, and better text selection and link handling.

### New features

- Assign a keyboard shortcut to any launch preset. Programs can also report status on tabs and panes using OSC 7501.
- Configure OpenType font features, cursor and selection colors, and the visual bell. Selection colors follow the system by default. Two Forge high-contrast color schemes are available.
- Use **Open With** on links to local files and folders.

### Improvements and fixes

- Word and link selection follow their boundaries while you drag. Keyboard and mouse selections stay aligned when the terminal scrolls, and links in Markdown remain distinct from surrounding text.
- Cell backgrounds and pane dividers align to physical pixels. Close confirmations distinguish tabs from panes, and changing the default launch preset no longer crashes the app.
- Terminal apps receive horizontal scrolling and can request Shift-modified mouse input.

### macOS and upstream

- Zirq keeps its bidirectional rendering and logical copy and search for Arabic, Persian, and Hebrew. Existing profiles, shortcuts, and presets carry over.
- Requires Apple Silicon and macOS 14.4 or later. This release uses libghostty-vt 1.1.0 with Zirq’s direction-control patch and includes KDE Kwi 0.3.0 and follow-up fixes. [KDE Kwi baseline](https://github.com/KDE/kwi/commit/b85491afbdec7c2367b29b18cabcf4416da1c795)

See the [source changes since Zirq 0.3.6](https://github.com/MohamedElashri/zirq/compare/v0.3.6...v0.4.0).

## Earlier releases

See the [published release notes](https://github.com/MohamedElashri/zirq/releases).
