# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

MouseHighlighter is a macOS menu bar app (SwiftUI + AppKit) that draws a colored circle overlay around the mouse cursor. It runs as an accessory app (`LSUIElement = true`) with no Dock icon — interaction is entirely through the status bar item.

## Build & Run

```bash
# Build (Release)
xcodebuild -project MouseHighlighter/MouseHighlighter.xcodeproj -scheme MouseHighlighter -configuration Release build

# Build to specific directory
xcodebuild -project MouseHighlighter/MouseHighlighter.xcodeproj -scheme MouseHighlighter -configuration Release SYMROOT=MouseHighlighter/build build

# Run the built app
open MouseHighlighter/build/Build/Products/Release/MouseHighlighter.app
```

- Xcode project, no SPM dependencies
- Deployment target: macOS 13.0, Swift 5
- Bundle ID: `com.mousehighlighter.app`
- Requires Accessibility permission (prompted on first launch via `AXIsProcessTrustedWithOptions`)

## Architecture

**App lifecycle**: `MouseHighlighterApp` (SwiftUI `@main`) delegates everything to `AppDelegate` via `@NSApplicationDelegateAdaptor`. The AppDelegate owns all runtime objects.

**Core loop**: `MouseTracker` uses a `CVDisplayLink` callback (synced to display refresh rate) that reads `NSEvent.mouseLocation` on each frame and fires `onMouseMove`. This avoids event interception — the cursor is never affected.

**Rendering**: `OverlayWindow` is a borderless, transparent, click-through `NSWindow` spanning all screens. It sits just below the cursor window level. A single `CAShapeLayer` draws the highlight circle, updated every frame via `updateCircle(at:radius:thickness:color:isVisible:)`.

**Settings**: `SettingsModel` (ObservableObject) persists radius, thickness, color, and enabled state to `UserDefaults`. The `SettingsView` popover appears on left-click of the status bar icon; right-click shows a context menu with toggle/quit.
