import Foundation
import SwiftData

@Model
final class PlayerProgressModel {
    @Attribute(.unique) var id: String
    var coins: Int
    var completedQuests: Int
    var totalFocusMinutes: Int
    var selectedCharacterClassRaw: String
    var selectedBodyStyleRaw: String = CharacterBodyStyle.boy.rawValue
    var currentZoneID: String
    var currentZoneProgress: Int
    var soundEnabled: Bool
    var createdAt: Date
    var lastUpdatedAt: Date

    init(
        id: String = "local-player",
        coins: Int = 120,
        completedQuests: Int = 0,
        totalFocusMinutes: Int = 0,
        selectedCharacterClassRaw: String = "",
        selectedBodyStyleRaw: String = CharacterBodyStyle.boy.rawValue,
        currentZoneID: String = "forest-path",
        currentZoneProgress: Int = 0,
        soundEnabled: Bool = true,
        createdAt: Date = .now,
        lastUpdatedAt: Date = .now
    ) {
        self.id = id
        self.coins = coins
        self.completedQuests = completedQuests
        self.totalFocusMinutes = totalFocusMinutes
        self.selectedCharacterClassRaw = selectedCharacterClassRaw
        self.selectedBodyStyleRaw = selectedBodyStyleRaw
        self.currentZoneID = currentZoneID
        self.currentZoneProgress = currentZoneProgress
        self.soundEnabled = soundEnabled
        self.createdAt = createdAt
        self.lastUpdatedAt = lastUpdatedAt
    }

    var selectedCharacterClass: CharacterClassModel? {
        get { CharacterClassModel(rawValue: selectedCharacterClassRaw) }
        set { selectedCharacterClassRaw = newValue?.rawValue ?? "" }
    }

    var selectedBodyStyle: CharacterBodyStyle {
        get { CharacterBodyStyle(rawValue: selectedBodyStyleRaw) ?? .boy }
        set { selectedBodyStyleRaw = newValue.rawValue }
    }
}
