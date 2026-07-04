import SwiftUI

struct PixelCharacterView: View {
    let characterClass: CharacterClassModel
    let equippedItems: [ShopItemModel]
    let isWalking: Bool
    let isReacting: Bool
    var size: CGFloat = 156

    var body: some View {
        TimelineView(.animation) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            let bob = isWalking ? CGFloat(sin(time * 7) * 3) : 0
            let step = isWalking ? sin(time * 9) : 0
            let react = isReacting ? CGFloat(sin(time * 16) * 3) : 0
            let palette = characterClass.palette
            let cloak = cloakColor(defaultColor: palette.cloak)
            let armor = armorColor(defaultColor: palette.tunic)

            ZStack {
                if let trail = equipped(.walkingTrails) {
                    PixelTrail(visualKey: trail.visualKey, phase: time)
                        .offset(y: size * 0.32)
                }

                if let pet = equipped(.pets) {
                    PixelPet(visualKey: pet.visualKey, phase: time, unit: size / 32)
                        .offset(x: -size * 0.42, y: size * 0.24)
                }

                characterBlocks(
                    unit: size / 32,
                    step: step,
                    react: react,
                    palette: palette,
                    cloak: cloak,
                    armor: armor
                )
                .offset(y: bob)
            }
            .frame(width: size, height: size)
            .accessibilityLabel(characterClass.title)
        }
    }

    private func equipped(_ category: ShopCategory) -> ShopItemModel? {
        equippedItems.first { $0.category == category && $0.isEquipped }
    }

    private func cloakColor(defaultColor: Color) -> Color {
        guard let item = equipped(.cloaks) else { return defaultColor }
        switch item.visualKey {
        case "cloak-moss":
            return Color(hex: 0x557F4E)
        case "cloak-star":
            return Color(hex: 0x4F528D)
        default:
            return defaultColor
        }
    }

    private func armorColor(defaultColor: Color) -> Color {
        guard let item = equipped(.armor) else { return defaultColor }
        switch item.visualKey {
        case "armor-tea":
            return Color(hex: 0x9ABD72)
        case "armor-acorn":
            return Color(hex: 0xC18A55)
        default:
            return defaultColor
        }
    }

    @ViewBuilder
    private func characterBlocks(
        unit: CGFloat,
        step: Double,
        react: CGFloat,
        palette: CharacterPalette,
        cloak: Color,
        armor: Color
    ) -> some View {
        ZStack {
            block(x: 7, y: 29, w: 19, h: 2, color: Color.pixelInk.opacity(0.28), unit: unit)

            block(x: 8, y: 9, w: 16, h: 18, color: Color.pixelInk, unit: unit)
            block(x: 9, y: 10, w: 14, h: 17, color: cloak.opacity(0.95), unit: unit)
            block(x: 10, y: 11, w: 2, h: 14, color: Color.white.opacity(0.14), unit: unit)
            block(x: 21, y: 12, w: 1, h: 12, color: Color.pixelInk.opacity(0.24), unit: unit)

            block(x: 12, y: 25, w: 3, h: 3, color: Color(hex: 0x3D2F2B), unit: unit)
                .offset(x: CGFloat(step) * 2.4)
            block(x: 18, y: 25, w: 3, h: 3, color: Color(hex: 0x3D2F2B), unit: unit)
                .offset(x: CGFloat(-step) * 2.4)
            block(x: 11, y: 27, w: 5, h: 2, color: Color.pixelInk, unit: unit)
                .offset(x: CGFloat(step) * 2.4)
            block(x: 17, y: 27, w: 5, h: 2, color: Color.pixelInk, unit: unit)
                .offset(x: CGFloat(-step) * 2.4)
            block(x: 12, y: 21, w: 3, h: 5, color: palette.trim, unit: unit)
                .offset(y: CGFloat(step) * 1.7)
            block(x: 18, y: 21, w: 3, h: 5, color: palette.trim.opacity(0.9), unit: unit)
                .offset(y: CGFloat(-step) * 1.7)

            block(x: 10, y: 13, w: 13, h: 10, color: Color.pixelInk, unit: unit)
            block(x: 11, y: 13, w: 11, h: 10, color: armor, unit: unit)
            block(x: 11, y: 15, w: 11, h: 2, color: palette.trim, unit: unit)
            block(x: 13, y: 18, w: 7, h: 1, color: Color.pixelInk.opacity(0.55), unit: unit)
            block(x: 15, y: 19, w: 3, h: 3, color: palette.accent, unit: unit)
            block(x: 12, y: 22, w: 9, h: 2, color: cloak.opacity(0.78), unit: unit)

            block(x: 7, y: 14, w: 4, h: 8, color: Color.pixelInk, unit: unit)
                .offset(y: CGFloat(-step) * 1.5)
            block(x: 8, y: 15, w: 3, h: 7, color: cloak, unit: unit)
                .offset(y: CGFloat(-step) * 1.5)
            block(x: 8, y: 22, w: 3, h: 2, color: palette.skin, unit: unit)
                .offset(y: CGFloat(-step) * 1.5)
            block(x: 22, y: 14, w: 4, h: 8, color: Color.pixelInk, unit: unit)
                .offset(y: CGFloat(step) * 1.5)
            block(x: 22, y: 15, w: 3, h: 7, color: cloak, unit: unit)
                .offset(y: CGFloat(step) * 1.5)
            block(x: 22, y: 22, w: 3, h: 2, color: palette.skin, unit: unit)
                .offset(y: CGFloat(step) * 1.5)

            block(x: 10, y: 4, w: 13, h: 10, color: Color.pixelInk, unit: unit)
                .offset(x: react)
            block(x: 11, y: 5, w: 11, h: 9, color: palette.skin, unit: unit)
                .offset(x: react)
            block(x: 11, y: 4, w: 11, h: 4, color: palette.hair, unit: unit)
                .offset(x: react)
            block(x: 10, y: 6, w: 2, h: 5, color: palette.hair, unit: unit)
                .offset(x: react)
            block(x: 21, y: 6, w: 2, h: 5, color: palette.hair.opacity(0.9), unit: unit)
                .offset(x: react)
            block(x: 13, y: 9, w: 2, h: 2, color: Color.pixelInk, unit: unit)
                .offset(x: react)
            block(x: 18, y: 9, w: 2, h: 2, color: Color.pixelInk, unit: unit)
                .offset(x: react)
            block(x: 14, y: 12, w: 5, h: 1, color: Color(hex: 0x8A5546), unit: unit)
                .offset(x: react)
            block(x: 11, y: 11, w: 2, h: 1, color: Color(hex: 0xE78B84), unit: unit)
                .offset(x: react)
            block(x: 20, y: 11, w: 2, h: 1, color: Color(hex: 0xE78B84), unit: unit)
                .offset(x: react)

            classDetails(unit: unit, react: react, palette: palette, cloak: cloak)

            if let hat = equipped(.hats) {
                hatBlocks(visualKey: hat.visualKey, unit: unit, react: react)
            }

            weaponBlocks(unit: unit, palette: palette, step: step)
        }
        .frame(width: unit * 32, height: unit * 32)
    }

    @ViewBuilder
    private func classDetails(unit: CGFloat, react: CGFloat, palette: CharacterPalette, cloak: Color) -> some View {
        switch characterClass {
        case .mage:
            block(x: 13, y: 1, w: 7, h: 3, color: Color.pixelInk, unit: unit)
                .offset(x: react)
            block(x: 14, y: 0, w: 5, h: 4, color: cloak, unit: unit)
                .offset(x: react)
            block(x: 16, y: 0, w: 2, h: 1, color: palette.trim, unit: unit)
                .offset(x: react)
            block(x: 25, y: 6, w: 1, h: 1, color: palette.trim, unit: unit)
            block(x: 27, y: 8, w: 1, h: 1, color: palette.accent, unit: unit)
        case .rogue:
            block(x: 10, y: 4, w: 13, h: 3, color: cloak.opacity(0.92), unit: unit)
                .offset(x: react)
            block(x: 12, y: 9, w: 9, h: 1, color: Color.pixelInk.opacity(0.58), unit: unit)
                .offset(x: react)
            block(x: 10, y: 14, w: 12, h: 2, color: palette.accent, unit: unit)
            block(x: 6, y: 19, w: 4, h: 1, color: palette.trim, unit: unit)
        case .knight:
            block(x: 10, y: 3, w: 13, h: 4, color: Color.pixelInk, unit: unit)
                .offset(x: react)
            block(x: 11, y: 3, w: 11, h: 4, color: Color(hex: 0xC7D1D5), unit: unit)
                .offset(x: react)
            block(x: 15, y: 2, w: 3, h: 2, color: palette.trim, unit: unit)
                .offset(x: react)
            block(x: 6, y: 16, w: 5, h: 6, color: Color(hex: 0x93B9D8), unit: unit)
            block(x: 7, y: 17, w: 3, h: 4, color: Color(hex: 0xD7DDE0), unit: unit)
        case .ranger:
            block(x: 9, y: 3, w: 13, h: 2, color: Color.pixelInk, unit: unit)
                .offset(x: react)
            block(x: 10, y: 2, w: 11, h: 3, color: cloak, unit: unit)
                .offset(x: react)
            block(x: 20, y: 1, w: 4, h: 2, color: palette.trim, unit: unit)
                .offset(x: react)
            block(x: 22, y: 2, w: 2, h: 1, color: palette.accent, unit: unit)
                .offset(x: react)
            block(x: 23, y: 12, w: 2, h: 8, color: Color(hex: 0x7A573C), unit: unit)
        }
    }

    @ViewBuilder
    private func weaponBlocks(unit: CGFloat, palette: CharacterPalette, step: Double) -> some View {
        let weapon = equipped(.weapons)?.visualKey ?? "weapon-pencil"

        switch weapon {
        case "weapon-lantern":
            block(x: 26, y: 16, w: 1, h: 8, color: Color(hex: 0x5D4432), unit: unit)
                .offset(y: CGFloat(step) * 1.5)
            block(x: 24, y: 23, w: 5, h: 5, color: Color(hex: 0xF1C35B), unit: unit)
                .offset(y: CGFloat(step) * 1.5)
            block(x: 26, y: 24, w: 1, h: 2, color: Color(hex: 0xFFF1A8), unit: unit)
                .offset(y: CGFloat(step) * 1.5)
        default:
            block(x: 25, y: 11, w: 1, h: 13, color: Color(hex: 0x6F4B35), unit: unit)
                .rotationEffect(.degrees(step * 4), anchor: .bottom)
            block(x: 24, y: 10, w: 3, h: 2, color: palette.trim, unit: unit)
                .rotationEffect(.degrees(step * 4), anchor: .bottom)
        }
    }

    @ViewBuilder
    private func hatBlocks(visualKey: String, unit: CGFloat, react: CGFloat) -> some View {
        switch visualKey {
        case "hat-moon":
            block(x: 9, y: 3, w: 15, h: 2, color: Color(hex: 0x465C95), unit: unit)
                .offset(x: react)
            block(x: 13, y: 1, w: 7, h: 2, color: Color(hex: 0xF1D36D), unit: unit)
                .offset(x: react)
        default:
            block(x: 8, y: 3, w: 17, h: 2, color: Color(hex: 0xB95D76), unit: unit)
                .offset(x: react)
            block(x: 11, y: 1, w: 9, h: 3, color: Color(hex: 0xE7A068), unit: unit)
                .offset(x: react)
        }
    }

    private func block(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, color: Color, unit: CGFloat) -> some View {
        Rectangle()
            .fill(color)
            .frame(width: unit * w, height: unit * h)
            .position(x: unit * (x + w / 2), y: unit * (y + h / 2))
    }
}

private struct PixelTrail: View {
    let visualKey: String
    let phase: TimeInterval

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<5, id: \.self) { index in
                let alpha = 0.25 + 0.14 * Double(index)
                Rectangle()
                    .fill(visualKey == "trail-firefly" ? Color.pixelGold : Color.pixelMint)
                    .frame(width: 7, height: 7)
                    .opacity(alpha)
                    .offset(y: CGFloat(sin(phase * 5 + Double(index)) * 4))
            }
        }
    }
}

private struct PixelPet: View {
    let visualKey: String
    let phase: TimeInterval
    let unit: CGFloat

    var body: some View {
        let hop = CGFloat(sin(phase * 5) * 3)
        ZStack {
            if visualKey == "pet-sprout" {
                block(x: 1, y: 3, w: 4, h: 3, color: Color(hex: 0x79B863))
                block(x: 2, y: 1, w: 2, h: 2, color: Color(hex: 0xF4D66D))
                block(x: 2, y: 4, w: 1, h: 1, color: Color.pixelInk)
                block(x: 4, y: 4, w: 1, h: 1, color: Color.pixelInk)
            } else {
                block(x: 1, y: 2, w: 5, h: 4, color: Color(hex: 0xF2D789))
                block(x: 2, y: 1, w: 3, h: 1, color: Color(hex: 0xE4B768))
                block(x: 2, y: 4, w: 1, h: 1, color: Color.pixelInk)
                block(x: 4, y: 4, w: 1, h: 1, color: Color.pixelInk)
            }
        }
        .frame(width: unit * 7, height: unit * 7)
        .offset(y: hop)
    }

    private func block(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, color: Color) -> some View {
        Rectangle()
            .fill(color)
            .frame(width: unit * w, height: unit * h)
            .position(x: unit * (x + w / 2), y: unit * (y + h / 2))
    }
}
