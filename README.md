# Pale In Comparison

A macOS menu bar app that makes your screen less stimulating, then locks it that way. It combines a blue light filter with a Cold Turkey-style lock: a translucent pane covers every display, and once you lock it, you can't change it or turn it off until the time you chose.

## Features

- Opacity, warmth, grain, and vignette, with four presets
- A lock, for up to 72 hours, unless opacity is over 80% or grain is over 20%
- Works across multiple displays, Spaces, and full-screen apps

## How the lock works

While Pale is locked, every control is disabled, including Quit. macOS runs Pale as a LaunchAgent, so if you force quit it, it reopens. The lock is saved, so it also survives a restart.

It's a commitment device, not a security feature. Someone determined can still get around it by turning Pale off in System Settings > General > Login Items, or by changing the system clock.

## Limits

- The pane doesn't cover the menu bar, its menus, or Mission Control.
- It mutes color but isn't true greyscale. For that, also turn on Accessibility > Display > Color Filters.

## Build

Requires macOS 14.2 or later and Apple's command line tools (`xcode-select --install`). Xcode is optional.

```
sh build.sh
open "build/Pale In Comparison.app"
```

This makes a test version that always closes when you force quit it. For the real version, run `sh build.sh release`, copy the app from `build` to `/Applications`, and open it.
