import Foundation
import SwiftData

@Model
final class ZoneModel {
    @Attribute(.unique) var id: String
    var name: String
    var summary: String
    var orderIndex: Int
    var progress: Int
    var isUnlocked: Bool
    var paletteKey: String

    init(
        id: String,
        name: String,
        summary: String,
        orderIndex: Int,
        progress: Int = 0,
        isUnlocked: Bool = false,
        paletteKey: String
    ) {
        self.id = id
        self.name = name
        self.summary = summary
        self.orderIndex = orderIndex
        self.progress = progress
        self.isUnlocked = isUnlocked
        self.paletteKey = paletteKey
    }
}

struct ZoneSeedItem {
    let id: String
    let name: String
    let summary: String
    let orderIndex: Int
    let progress: Int
    let isUnlocked: Bool
    let paletteKey: String
}
