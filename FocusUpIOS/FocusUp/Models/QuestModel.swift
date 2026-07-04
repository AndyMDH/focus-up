import Foundation
import SwiftUI

struct QuestModel: Identifiable, Equatable {
    let id: String
    let name: String
    let durationMinutes: Int
    let rewardCoins: Int
    let rewardXP: Int
    let zoneProgress: Int
    let flavorText: String
    let possibleEnemies: [EnemyKind]

    var durationSeconds: Int { durationMinutes * 60 }
}

struct QuestReward: Identifiable, Equatable {
    let id = UUID()
    let questName: String
    let coins: Int
    let xp: Int
    let zoneProgress: Int
    let itemFoundName: String?
    let completedAt: Date
}

enum QuestRunStatus: Equatable {
    case idle
    case running
    case completed
}

struct EnemyInstance: Identifiable, Equatable {
    let id = UUID()
    let kind: EnemyKind
    let lane: CGFloat
    let scale: CGFloat
    let spawnedAt: Date
}

enum EnemyKind: String, CaseIterable, Codable, Identifiable {
    case scrollGoblin = "Scroll Goblin"
    case doubtSlime = "Doubt Slime"
    case notificationBat = "Notification Bat"
    case overthinkingWisp = "Overthinking Wisp"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .scrollGoblin: Color(hex: 0x79A75A)
        case .doubtSlime: Color(hex: 0x67B8B0)
        case .notificationBat: Color(hex: 0x5B4A7D)
        case .overthinkingWisp: Color(hex: 0xB6A0E8)
        }
    }

    var accentColor: Color {
        switch self {
        case .scrollGoblin: Color(hex: 0xF0C46A)
        case .doubtSlime: Color(hex: 0xBCE9E2)
        case .notificationBat: Color(hex: 0xF0797E)
        case .overthinkingWisp: Color(hex: 0xF7E6FF)
        }
    }
}
