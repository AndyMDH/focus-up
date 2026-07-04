# Focus-Up iOS MVP

Native SwiftUI MVP for Focus-Up, a cozy pixel-RPG focus quest app.

## Run in Xcode

1. Open `FocusUpIOS/FocusUp.xcodeproj`.
2. Select the `FocusUp` scheme.
3. Choose an iPhone simulator running iOS 17 or newer.
4. Press Run.

This project uses SwiftData, so the deployment target is iOS 17.

## Architecture

- `App/FocusUpApp.swift` starts the SwiftUI app and attaches the SwiftData model container.
- `Models/` contains SwiftData persisted models plus value models for quests, enemies, shop categories, and character classes.
- `Persistence/SwiftDataManager.swift` builds the `ModelContainer` and seeds first-launch data.
- `ViewModels/QuestViewModel.swift` owns the active quest timer, quest status, progress fraction, and distraction enemy spawns.
- `Views/MainGameView.swift` composes the main forest scene, HUD, right-side menu, quest controls, reward application, and zone unlocking.
- `Views/Pixel*.swift` files provide placeholder pixel-art characters, enemies, panels, buttons, progress bars, and the forest path.
- Shop, inventory, zones, character selection, settings, quest selection, and completion screens are split into dedicated SwiftUI views.
- The main character uses a denser 48-cell placeholder sprite, a looping walk cycle, tap-to-jump interaction, and boy/girl body style selection.

## SwiftData

SwiftData stores:

- Player coins, selected starter class, completed quest count, total focus minutes, current zone, and sound setting.
- Selected boy/girl body style.
- Zone unlock state and progress.
- Shop item ownership and equipped state.

Seed data is inserted on first launch from `GameContent`.

## Mocked for MVP

- Pixel characters, enemies, pets, trails, and backgrounds are SwiftUI rectangle-based placeholders.
- Shop inventory is seeded mock data.
- Item drops use simple local logic after longer quests or every third completed quest.
- XP is shown as a reward but not yet used for a separate level system.
- There is no backend, authentication, cloud sync, analytics, or real audio.

## Replacing Placeholder Sprites

The fastest upgrade path is to keep `PixelCharacterView` and `PixelEnemyView` as adapter components and swap their rectangle bodies for sprite renderers:

1. Add sprite sheets to an asset catalog.
2. Create a `SpriteAnimation` value model with sheet name, frame size, frame count, and frame timing.
3. Map `CharacterClassModel`, equipped `ShopItemModel.visualKey`, and `EnemyKind` to sprite animation keys.
4. Replace the block drawing in `PixelCharacterView` and `PixelEnemyView` with an `Image` frame renderer or a small SpriteKit scene.
5. Preserve the same inputs: class, equipped items, walking state, reacting state, and enemy kind.

## Recommended Next Steps

- Add a debug-only short quest preset for rapid simulator testing.
- Add local notifications for quest completion.
- Add real pixel sprite sheets and asset catalog app icons.
- Add sound effects for start, enemy appearance, early end, and reward collection.
- Add widgets or Live Activities once the core quest loop is stable.
