import Foundation
import SwiftData

enum SwiftDataManager {
    static let sharedContainer: ModelContainer = {
        let schema = Schema([
            PlayerProgressModel.self,
            ZoneModel.self,
            ShopItemModel.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Unable to create SwiftData container: \(error)")
        }
    }()

    @MainActor
    static func seedIfNeeded(context: ModelContext) {
        do {
            let progress = try context.fetch(FetchDescriptor<PlayerProgressModel>())
            if progress.isEmpty {
                context.insert(PlayerProgressModel())
            }

            let zones = try context.fetch(FetchDescriptor<ZoneModel>())
            let existingZoneIDs = Set(zones.map(\.id))
            for zone in GameContent.zones where !existingZoneIDs.contains(zone.id) {
                context.insert(
                    ZoneModel(
                        id: zone.id,
                        name: zone.name,
                        summary: zone.summary,
                        orderIndex: zone.orderIndex,
                        progress: zone.progress,
                        isUnlocked: zone.isUnlocked,
                        paletteKey: zone.paletteKey
                    )
                )
            }

            let shopItems = try context.fetch(FetchDescriptor<ShopItemModel>())
            let existingItemIDs = Set(shopItems.map(\.id))
            for item in GameContent.shopItems where !existingItemIDs.contains(item.id) {
                context.insert(
                    ShopItemModel(
                        id: item.id,
                        name: item.name,
                        category: item.category,
                        price: item.price,
                        isOwned: item.isOwned,
                        isEquipped: item.isEquipped,
                        visualKey: item.visualKey,
                        detail: item.detail
                    )
                )
            }

            try context.save()
        } catch {
            assertionFailure("Unable to seed Focus-Up SwiftData defaults: \(error)")
        }
    }
}
