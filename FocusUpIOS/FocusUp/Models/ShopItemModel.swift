import Foundation
import SwiftData

enum ShopCategory: String, CaseIterable, Codable, Identifiable {
    case cloaks
    case armor
    case hats
    case weapons
    case pets
    case walkingTrails
    case backgrounds
    case studyRoomDecorations

    var id: String { rawValue }

    var title: String {
        switch self {
        case .cloaks: "Cloaks"
        case .armor: "Armor"
        case .hats: "Hats"
        case .weapons: "Weapons"
        case .pets: "Pets"
        case .walkingTrails: "Walking trails"
        case .backgrounds: "Backgrounds"
        case .studyRoomDecorations: "Study room"
        }
    }

    var iconName: String {
        switch self {
        case .cloaks: "theatermasks.fill"
        case .armor: "shield.lefthalf.filled"
        case .hats: "graduationcap.fill"
        case .weapons: "wand.and.stars"
        case .pets: "sparkle"
        case .walkingTrails: "shoeprints.fill"
        case .backgrounds: "photo.fill"
        case .studyRoomDecorations: "lamp.desk.fill"
        }
    }
}

@Model
final class ShopItemModel {
    @Attribute(.unique) var id: String
    var name: String
    var categoryRaw: String
    var price: Int
    var isOwned: Bool
    var isEquipped: Bool
    var visualKey: String
    var detail: String

    init(
        id: String,
        name: String,
        category: ShopCategory,
        price: Int,
        isOwned: Bool = false,
        isEquipped: Bool = false,
        visualKey: String,
        detail: String
    ) {
        self.id = id
        self.name = name
        self.categoryRaw = category.rawValue
        self.price = price
        self.isOwned = isOwned
        self.isEquipped = isEquipped
        self.visualKey = visualKey
        self.detail = detail
    }

    var category: ShopCategory {
        get { ShopCategory(rawValue: categoryRaw) ?? .cloaks }
        set { categoryRaw = newValue.rawValue }
    }
}

struct ShopSeedItem {
    let id: String
    let name: String
    let category: ShopCategory
    let price: Int
    let isOwned: Bool
    let isEquipped: Bool
    let visualKey: String
    let detail: String
}
