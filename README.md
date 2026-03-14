# MouseHighlighter

A lightweight macOS menu bar app that draws a colored circle around your mouse cursor — useful for screen recordings, presentations, and accessibility.

## Features

- Colored halo follows your cursor everywhere: across spaces, fullscreen apps, and multiple monitors
- Customizable radius, thickness, and color with live preview
- Runs in the menu bar — no Dock icon, no windows in your way
- Click-through overlay — never interferes with your clicks

## Install

1. Download `MouseHighlighter.dmg` from [Releases](https://github.com/Araav7/MouseHighlighter/releases)
2. Open the DMG and drag **MouseHighlighter** into **Applications**
3. Launch the app — grant Accessibility permission when prompted (required to track the cursor)

## Usage

- **Left-click** the menu bar icon to open settings (radius, thickness, color)
- **Right-click** to toggle the highlighter on/off or quit

## Build from Source

Requires Xcode and macOS 13.0+.

```bash
git clone https://github.com/Araav7/MouseHighlighter.git
cd MouseHighlighter/MouseHighlighter
xcodebuild -project MouseHighlighter.xcodeproj -scheme MouseHighlighter -configuration Release build
```

The built app will be in Xcode's DerivedData directory. To create a DMG:

```bash
mkdir -p dmg_staging
cp -R ~/Library/Developer/Xcode/DerivedData/MouseHighlighter-*/Build/Products/Release/MouseHighlighter.app dmg_staging/
ln -s /Applications dmg_staging/Applications
hdiutil create -volname "MouseHighlighter" -srcfolder dmg_staging -ov -format UDZO MouseHighlighter.dmg
```
