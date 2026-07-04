# Focus Up

A cozy fantasy focus timer where completed sessions grow a pixel companion and earn coins for wardrobe items.

## Product Direction

- Native iOS MVP now lives in `FocusUpIOS`.
- The Vite app in `src` remains a mobile-first web prototype.
- Focus sessions award coins and growth when completed.
- Coins buy cosmetic gear, pets, trails, backgrounds, and study room decorations.
- No RPG stats.
- Progress saves locally on the device.

## Native iOS MVP

Open `FocusUpIOS/FocusUp.xcodeproj` in Xcode and run the `FocusUp` scheme on an iPhone simulator with iOS 17 or newer.

The iOS app uses SwiftUI and SwiftData. It includes focus quests, a walking pixel-style character, distraction enemies, zone unlock progress, starter classes, a right-side HUD menu, shop buying/equipping, inventory, zones, settings, and a quest completion reward screen.

## Run Locally

For the web prototype:

```bash
npm install
npm run dev
```

## Build

```bash
npm run build
```
