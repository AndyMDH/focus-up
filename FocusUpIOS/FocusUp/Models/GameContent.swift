import Foundation

enum GameContent {
    static let quests: [QuestModel] = [
        QuestModel(
            id: "forest-walk",
            name: "Forest Walk",
            durationMinutes: 15,
            rewardCoins: 30,
            rewardXP: 10,
            zoneProgress: 18,
            flavorText: "A gentle path for warming up your focus.",
            possibleEnemies: [.scrollGoblin, .doubtSlime]
        ),
        QuestModel(
            id: "deep-work-trail",
            name: "Deep Work Trail",
            durationMinutes: 25,
            rewardCoins: 55,
            rewardXP: 20,
            zoneProgress: 28,
            flavorText: "A longer trail through thick moss and quiet pages.",
            possibleEnemies: [.scrollGoblin, .doubtSlime, .notificationBat]
        ),
        QuestModel(
            id: "library-expedition",
            name: "Library Expedition",
            durationMinutes: 45,
            rewardCoins: 105,
            rewardXP: 36,
            zoneProgress: 42,
            flavorText: "A focused trek toward the stacks beyond the trees.",
            possibleEnemies: [.doubtSlime, .notificationBat, .overthinkingWisp]
        ),
        QuestModel(
            id: "boss-focus-quest",
            name: "Boss Focus Quest",
            durationMinutes: 60,
            rewardCoins: 150,
            rewardXP: 55,
            zoneProgress: 60,
            flavorText: "A full quest against the loudest distractions.",
            possibleEnemies: EnemyKind.allCases
        )
    ]

    static let zones: [ZoneSeedItem] = [
        ZoneSeedItem(
            id: "forest-path",
            name: "Forest Path",
            summary: "Moss, lanterns, and soft steps.",
            orderIndex: 0,
            progress: 0,
            isUnlocked: true,
            paletteKey: "forest"
        ),
        ZoneSeedItem(
            id: "magical-library",
            name: "Magical Library",
            summary: "Tall shelves and quiet spellwork.",
            orderIndex: 1,
            progress: 0,
            isUnlocked: false,
            paletteKey: "library"
        ),
        ZoneSeedItem(
            id: "moonlit-village",
            name: "Moonlit Village",
            summary: "Warm windows under a blue night.",
            orderIndex: 2,
            progress: 0,
            isUnlocked: false,
            paletteKey: "village"
        ),
        ZoneSeedItem(
            id: "crystal-cave",
            name: "Crystal Cave",
            summary: "Clear echoes and glowing stones.",
            orderIndex: 3,
            progress: 0,
            isUnlocked: false,
            paletteKey: "cave"
        ),
        ZoneSeedItem(
            id: "sky-garden",
            name: "Sky Garden",
            summary: "Floating planters and bright air.",
            orderIndex: 4,
            progress: 0,
            isUnlocked: false,
            paletteKey: "garden"
        )
    ]

    static let shopItems: [ShopSeedItem] = [
        ShopSeedItem(
            id: "apprentice-cloak",
            name: "Apprentice Cloak",
            category: .cloaks,
            price: 0,
            isOwned: true,
            isEquipped: true,
            visualKey: "cloak-apprentice",
            detail: "Soft starter cloak"
        ),
        ShopSeedItem(
            id: "mossy-study-cloak",
            name: "Mossy Study Cloak",
            category: .cloaks,
            price: 80,
            isOwned: false,
            isEquipped: false,
            visualKey: "cloak-moss",
            detail: "Green trim for forest quests"
        ),
        ShopSeedItem(
            id: "starfall-cape",
            name: "Starfall Cape",
            category: .cloaks,
            price: 180,
            isOwned: false,
            isEquipped: false,
            visualKey: "cloak-star",
            detail: "Tiny gold pixels along the hem"
        ),
        ShopSeedItem(
            id: "tea-leaf-tunic",
            name: "Tea Leaf Tunic",
            category: .armor,
            price: 110,
            isOwned: false,
            isEquipped: false,
            visualKey: "armor-tea",
            detail: "A gentle guard against doubt"
        ),
        ShopSeedItem(
            id: "acorn-guard-armor",
            name: "Acorn Guard Armor",
            category: .armor,
            price: 220,
            isOwned: false,
            isEquipped: false,
            visualKey: "armor-acorn",
            detail: "Chunky plates with a warm shine"
        ),
        ShopSeedItem(
            id: "library-beret",
            name: "Library Beret",
            category: .hats,
            price: 75,
            isOwned: false,
            isEquipped: false,
            visualKey: "hat-beret",
            detail: "A quiet study cap"
        ),
        ShopSeedItem(
            id: "moon-cap",
            name: "Moon Cap",
            category: .hats,
            price: 145,
            isOwned: false,
            isEquipped: false,
            visualKey: "hat-moon",
            detail: "Small brim, bright stitch"
        ),
        ShopSeedItem(
            id: "practice-pencil-wand",
            name: "Practice Pencil Wand",
            category: .weapons,
            price: 0,
            isOwned: true,
            isEquipped: true,
            visualKey: "weapon-pencil",
            detail: "Starter focus tool"
        ),
        ShopSeedItem(
            id: "focus-lantern",
            name: "Focus Lantern",
            category: .weapons,
            price: 160,
            isOwned: false,
            isEquipped: false,
            visualKey: "weapon-lantern",
            detail: "A little light for longer quests"
        ),
        ShopSeedItem(
            id: "notebook-sprite",
            name: "Notebook Sprite",
            category: .pets,
            price: 130,
            isOwned: false,
            isEquipped: false,
            visualKey: "pet-notebook",
            detail: "Hops beside the trail"
        ),
        ShopSeedItem(
            id: "lantern-sprout",
            name: "Lantern Sprout",
            category: .pets,
            price: 210,
            isOwned: false,
            isEquipped: false,
            visualKey: "pet-sprout",
            detail: "Glows when a quest is active"
        ),
        ShopSeedItem(
            id: "leaf-sparkle-trail",
            name: "Leaf Sparkle Trail",
            category: .walkingTrails,
            price: 90,
            isOwned: false,
            isEquipped: false,
            visualKey: "trail-leaf",
            detail: "Small green steps"
        ),
        ShopSeedItem(
            id: "firefly-steps",
            name: "Firefly Steps",
            category: .walkingTrails,
            price: 170,
            isOwned: false,
            isEquipped: false,
            visualKey: "trail-firefly",
            detail: "Warm pixels behind your boots"
        ),
        ShopSeedItem(
            id: "moonlit-study-grove",
            name: "Moonlit Study Grove",
            category: .backgrounds,
            price: 240,
            isOwned: false,
            isEquipped: false,
            visualKey: "background-moonlit",
            detail: "Cooler forest colors"
        ),
        ShopSeedItem(
            id: "quiet-rain-woods",
            name: "Quiet Rain Woods",
            category: .backgrounds,
            price: 260,
            isOwned: false,
            isEquipped: false,
            visualKey: "background-rain",
            detail: "Muted sky and damp leaves"
        ),
        ShopSeedItem(
            id: "potion-desk-lamp",
            name: "Potion Desk Lamp",
            category: .studyRoomDecorations,
            price: 95,
            isOwned: false,
            isEquipped: false,
            visualKey: "decor-lamp",
            detail: "A tiny room reward"
        ),
        ShopSeedItem(
            id: "stack-of-quest-books",
            name: "Stack of Quest Books",
            category: .studyRoomDecorations,
            price: 150,
            isOwned: false,
            isEquipped: false,
            visualKey: "decor-books",
            detail: "Cozy shelf clutter"
        )
    ]
}
