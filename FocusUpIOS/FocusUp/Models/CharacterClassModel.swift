import SwiftUI

enum CharacterBodyStyle: String, CaseIterable, Codable, Identifiable {
    case boy
    case girl

    var id: String { rawValue }

    var title: String {
        switch self {
        case .boy: "Boy"
        case .girl: "Girl"
        }
    }

    var iconName: String {
        switch self {
        case .boy: "figure.stand"
        case .girl: "figure.dress.line.vertical.figure"
        }
    }
}

enum CharacterClassModel: String, CaseIterable, Codable, Identifiable {
    case mage
    case rogue
    case knight
    case ranger

    var id: String { rawValue }

    var title: String {
        switch self {
        case .mage: "Mage"
        case .rogue: "Rogue"
        case .knight: "Knight"
        case .ranger: "Ranger"
        }
    }

    var subtitle: String {
        switch self {
        case .mage: "Soft spells and steady notes"
        case .rogue: "Quick steps and quiet focus"
        case .knight: "Calm guard of the study path"
        case .ranger: "Trail keeper with a warm lantern"
        }
    }

    var iconName: String {
        switch self {
        case .mage: "sparkles"
        case .rogue: "eye"
        case .knight: "shield.fill"
        case .ranger: "leaf.fill"
        }
    }

    var weaponName: String {
        switch self {
        case .mage: "wand"
        case .rogue: "dagger"
        case .knight: "practice sword"
        case .ranger: "bow"
        }
    }

    var palette: CharacterPalette {
        switch self {
        case .mage:
            CharacterPalette(
                cloak: Color(hex: 0x7161A8),
                tunic: Color(hex: 0x9BC7C5),
                trim: Color(hex: 0xF4D787),
                accent: Color(hex: 0xEFD6FF),
                skin: Color(hex: 0xF1BD8E),
                hair: Color(hex: 0x5F3B2E)
            )
        case .rogue:
            CharacterPalette(
                cloak: Color(hex: 0x4F7F6D),
                tunic: Color(hex: 0xD78F59),
                trim: Color(hex: 0xF5D28A),
                accent: Color(hex: 0xA7DCA7),
                skin: Color(hex: 0xE8B47E),
                hair: Color(hex: 0x3D2C28)
            )
        case .knight:
            CharacterPalette(
                cloak: Color(hex: 0x50748E),
                tunic: Color(hex: 0xD7DDE0),
                trim: Color(hex: 0xF3C35E),
                accent: Color(hex: 0x93B9D8),
                skin: Color(hex: 0xF0C098),
                hair: Color(hex: 0x77583B)
            )
        case .ranger:
            CharacterPalette(
                cloak: Color(hex: 0x6D8E52),
                tunic: Color(hex: 0xE3B56B),
                trim: Color(hex: 0xF6E4A9),
                accent: Color(hex: 0x8EC7A5),
                skin: Color(hex: 0xECB886),
                hair: Color(hex: 0x6A432C)
            )
        }
    }
}

struct CharacterPalette {
    let cloak: Color
    let tunic: Color
    let trim: Color
    let accent: Color
    let skin: Color
    let hair: Color
}
