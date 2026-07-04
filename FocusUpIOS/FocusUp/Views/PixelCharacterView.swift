import SwiftUI

struct PixelCharacterView: View {
    let characterClass: CharacterClassModel
    var bodyStyle: CharacterBodyStyle = .boy
    let equippedItems: [ShopItemModel]
    let isWalking: Bool
    let isReacting: Bool
    var jumpTrigger: Int = 0
    var size: CGFloat = 156
    @State private var jumpStartedAt: Date?

    var body: some View {
        TimelineView(.animation) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            let walkClock = isWalking ? time * 9 : time * 2
            let bob = isWalking ? CGFloat(abs(sin(walkClock)) * 3.5) : CGFloat(sin(walkClock) * 1.2)
            let step = isWalking ? sin(walkClock) : sin(walkClock) * 0.18
            let react = isReacting ? CGFloat(sin(time * 16) * 3) : 0
            let jumpOffset = jumpOffset(at: timeline.date)
            let palette = characterClass.palette
            let cloak = cloakColor(defaultColor: palette.cloak)
            let armor = armorColor(defaultColor: palette.tunic)

            ZStack {
                if let trail = equipped(.walkingTrails) {
                    PixelTrail(visualKey: trail.visualKey, phase: time)
                        .offset(y: size * 0.32)
                }

                if let pet = equipped(.pets) {
                    PixelPet(visualKey: pet.visualKey, phase: time, unit: size / 48)
                        .offset(x: -size * 0.42, y: size * 0.24)
                }

                characterBlocks(
                    unit: size / 48,
                    step: step,
                    react: react,
                    palette: palette,
                    cloak: cloak,
                    armor: armor
                )
                .offset(y: bob + jumpOffset)
            }
            .frame(width: size, height: size)
            .accessibilityLabel(characterClass.title)
        }
        .onChange(of: jumpTrigger) { _, _ in
            let startedAt = Date()
            jumpStartedAt = startedAt
            Task {
                try? await Task.sleep(for: .milliseconds(680))
                await MainActor.run {
                    if jumpStartedAt == startedAt {
                        jumpStartedAt = nil
                    }
                }
            }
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

    private func jumpOffset(at date: Date) -> CGFloat {
        guard let jumpStartedAt else { return 0 }
        let elapsed = date.timeIntervalSince(jumpStartedAt)
        guard elapsed < 0.68 else { return 0 }
        return -CGFloat(sin((elapsed / 0.68) * .pi) * 42)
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
            block(x: 12, y: 44, w: 26, h: 3, color: Color.pixelInk.opacity(0.28), unit: unit)

            block(x: 12, y: 15, w: 25, h: 27, color: Color.pixelInk, unit: unit)
            block(x: 13, y: 16, w: 23, h: 26, color: cloak.opacity(0.95), unit: unit)
            block(x: 15, y: 17, w: 2, h: 22, color: Color.white.opacity(0.16), unit: unit)
            block(x: 34, y: 18, w: 1, h: 21, color: Color.pixelInk.opacity(0.28), unit: unit)
            block(x: 16, y: 40, w: 17, h: 2, color: cloak.opacity(0.72), unit: unit)

            block(x: 17, y: 39, w: 5, h: 4, color: Color(hex: 0x3D2F2B), unit: unit)
                .offset(x: CGFloat(step) * 3.4)
            block(x: 27, y: 39, w: 5, h: 4, color: Color(hex: 0x3D2F2B), unit: unit)
                .offset(x: CGFloat(-step) * 3.4)
            block(x: 15, y: 42, w: 8, h: 3, color: Color.pixelInk, unit: unit)
                .offset(x: CGFloat(step) * 3.4)
            block(x: 26, y: 42, w: 8, h: 3, color: Color.pixelInk, unit: unit)
                .offset(x: CGFloat(-step) * 3.4)
            block(x: 18, y: 32, w: 5, h: 8, color: palette.trim, unit: unit)
                .offset(y: CGFloat(step) * 2.4)
            block(x: 27, y: 32, w: 5, h: 8, color: palette.trim.opacity(0.9), unit: unit)
                .offset(y: CGFloat(-step) * 2.4)
            block(x: 18, y: 34, w: 5, h: 2, color: Color.white.opacity(0.14), unit: unit)
                .offset(y: CGFloat(step) * 2.4)

            block(x: 15, y: 20, w: 19, h: 16, color: Color.pixelInk, unit: unit)
            block(x: 16, y: 20, w: 17, h: 16, color: armor, unit: unit)
            block(x: 17, y: 23, w: 15, h: 2, color: palette.trim, unit: unit)
            block(x: 18, y: 27, w: 12, h: 1, color: Color.pixelInk.opacity(0.55), unit: unit)
            block(x: 22, y: 29, w: 5, h: 4, color: palette.accent, unit: unit)
            block(x: 19, y: 35, w: 11, h: 2, color: cloak.opacity(0.78), unit: unit)
            block(x: 17, y: 21, w: 2, h: 14, color: Color.white.opacity(0.15), unit: unit)
            block(x: 31, y: 22, w: 1, h: 12, color: Color.pixelInk.opacity(0.22), unit: unit)

            block(x: 10, y: 22, w: 6, h: 11, color: Color.pixelInk, unit: unit)
                .offset(y: CGFloat(-step) * 2)
            block(x: 11, y: 23, w: 5, h: 10, color: cloak, unit: unit)
                .offset(y: CGFloat(-step) * 2)
            block(x: 11, y: 33, w: 5, h: 3, color: palette.skin, unit: unit)
                .offset(y: CGFloat(-step) * 2)
            block(x: 34, y: 22, w: 6, h: 11, color: Color.pixelInk, unit: unit)
                .offset(y: CGFloat(step) * 2)
            block(x: 34, y: 23, w: 5, h: 10, color: cloak, unit: unit)
                .offset(y: CGFloat(step) * 2)
            block(x: 34, y: 33, w: 5, h: 3, color: palette.skin, unit: unit)
                .offset(y: CGFloat(step) * 2)

            block(x: 15, y: 6, w: 19, h: 16, color: Color.pixelInk, unit: unit)
                .offset(x: react)
            block(x: 16, y: 7, w: 17, h: 15, color: palette.skin, unit: unit)
                .offset(x: react)
            hairBlocks(unit: unit, react: react, palette: palette)
            block(x: 19, y: 13, w: 2, h: 3, color: Color.pixelInk, unit: unit)
                .offset(x: react)
            block(x: 28, y: 13, w: 2, h: 3, color: Color.pixelInk, unit: unit)
                .offset(x: react)
            block(x: 21, y: 18, w: 7, h: 1, color: Color(hex: 0x8A5546), unit: unit)
                .offset(x: react)
            block(x: 16, y: 17, w: 2, h: 1, color: Color(hex: 0xE78B84), unit: unit)
                .offset(x: react)
            block(x: 31, y: 17, w: 2, h: 1, color: Color(hex: 0xE78B84), unit: unit)
                .offset(x: react)
            block(x: 23, y: 15, w: 2, h: 2, color: palette.skin.opacity(0.72), unit: unit)
                .offset(x: react)

            ForEach(0..<9, id: \.self) { index in
                let x = [18, 21, 25, 30, 15, 33, 20, 27, 31][index]
                let y = [24, 26, 25, 29, 32, 34, 37, 38, 22][index]
                block(x: CGFloat(x), y: CGFloat(y), w: 1, h: 1, color: index.isMultiple(of: 2) ? palette.trim.opacity(0.85) : Color.pixelInk.opacity(0.35), unit: unit)
            }

            classDetails(unit: unit, react: react, palette: palette, cloak: cloak)

            if let hat = equipped(.hats) {
                hatBlocks(visualKey: hat.visualKey, unit: unit, react: react)
            }

            weaponBlocks(unit: unit, palette: palette, step: step)
        }
        .frame(width: unit * 48, height: unit * 48)
    }

    @ViewBuilder
    private func hairBlocks(unit: CGFloat, react: CGFloat, palette: CharacterPalette) -> some View {
        switch bodyStyle {
        case .boy:
            block(x: 16, y: 6, w: 17, h: 7, color: palette.hair, unit: unit)
                .offset(x: react)
            block(x: 15, y: 9, w: 4, h: 7, color: palette.hair, unit: unit)
                .offset(x: react)
            block(x: 30, y: 9, w: 4, h: 6, color: palette.hair.opacity(0.92), unit: unit)
                .offset(x: react)
            block(x: 20, y: 5, w: 8, h: 2, color: palette.hair.opacity(1.05), unit: unit)
                .offset(x: react)
        case .girl:
            block(x: 16, y: 5, w: 17, h: 8, color: palette.hair, unit: unit)
                .offset(x: react)
            block(x: 14, y: 8, w: 5, h: 15, color: palette.hair, unit: unit)
                .offset(x: react)
            block(x: 30, y: 8, w: 5, h: 15, color: palette.hair.opacity(0.94), unit: unit)
                .offset(x: react)
            block(x: 20, y: 4, w: 8, h: 2, color: palette.trim, unit: unit)
                .offset(x: react)
            block(x: 34, y: 18, w: 3, h: 6, color: palette.hair.opacity(0.8), unit: unit)
                .offset(x: react)
        }
    }

    @ViewBuilder
    private func classDetails(unit: CGFloat, react: CGFloat, palette: CharacterPalette, cloak: Color) -> some View {
        switch characterClass {
        case .mage:
            block(x: 18, y: 2, w: 13, h: 4, color: Color.pixelInk, unit: unit)
                .offset(x: react)
            block(x: 19, y: 1, w: 11, h: 5, color: cloak, unit: unit)
                .offset(x: react)
            block(x: 23, y: 0, w: 4, h: 2, color: palette.trim, unit: unit)
                .offset(x: react)
            block(x: 41, y: 10, w: 1, h: 1, color: palette.trim, unit: unit)
            block(x: 44, y: 13, w: 1, h: 1, color: palette.accent, unit: unit)
            block(x: 39, y: 16, w: 1, h: 1, color: Color.pixelCream, unit: unit)
        case .rogue:
            block(x: 15, y: 6, w: 20, h: 5, color: cloak.opacity(0.92), unit: unit)
                .offset(x: react)
            block(x: 18, y: 14, w: 14, h: 2, color: Color.pixelInk.opacity(0.58), unit: unit)
                .offset(x: react)
            block(x: 16, y: 21, w: 17, h: 3, color: palette.accent, unit: unit)
            block(x: 7, y: 30, w: 7, h: 2, color: palette.trim, unit: unit)
        case .knight:
            block(x: 15, y: 5, w: 20, h: 6, color: Color.pixelInk, unit: unit)
                .offset(x: react)
            block(x: 16, y: 5, w: 18, h: 6, color: Color(hex: 0xC7D1D5), unit: unit)
                .offset(x: react)
            block(x: 22, y: 3, w: 6, h: 3, color: palette.trim, unit: unit)
                .offset(x: react)
            block(x: 7, y: 25, w: 8, h: 10, color: Color(hex: 0x93B9D8), unit: unit)
            block(x: 8, y: 27, w: 6, h: 6, color: Color(hex: 0xD7DDE0), unit: unit)
        case .ranger:
            block(x: 14, y: 5, w: 20, h: 3, color: Color.pixelInk, unit: unit)
                .offset(x: react)
            block(x: 15, y: 3, w: 18, h: 5, color: cloak, unit: unit)
                .offset(x: react)
            block(x: 32, y: 2, w: 7, h: 3, color: palette.trim, unit: unit)
                .offset(x: react)
            block(x: 35, y: 4, w: 3, h: 1, color: palette.accent, unit: unit)
                .offset(x: react)
            block(x: 36, y: 20, w: 3, h: 13, color: Color(hex: 0x7A573C), unit: unit)
        }
    }

    @ViewBuilder
    private func weaponBlocks(unit: CGFloat, palette: CharacterPalette, step: Double) -> some View {
        let weapon = equipped(.weapons)?.visualKey ?? "weapon-pencil"

        switch weapon {
        case "weapon-lantern":
            block(x: 39, y: 24, w: 2, h: 12, color: Color(hex: 0x5D4432), unit: unit)
                .offset(y: CGFloat(step) * 1.5)
            block(x: 36, y: 35, w: 8, h: 8, color: Color(hex: 0xF1C35B), unit: unit)
                .offset(y: CGFloat(step) * 1.5)
            block(x: 39, y: 37, w: 2, h: 3, color: Color(hex: 0xFFF1A8), unit: unit)
                .offset(y: CGFloat(step) * 1.5)
        default:
            block(x: 39, y: 17, w: 2, h: 21, color: Color(hex: 0x6F4B35), unit: unit)
                .rotationEffect(.degrees(step * 4), anchor: .bottom)
            block(x: 37, y: 15, w: 6, h: 3, color: palette.trim, unit: unit)
                .rotationEffect(.degrees(step * 4), anchor: .bottom)
        }
    }

    @ViewBuilder
    private func hatBlocks(visualKey: String, unit: CGFloat, react: CGFloat) -> some View {
        switch visualKey {
        case "hat-moon":
            block(x: 14, y: 5, w: 23, h: 3, color: Color(hex: 0x465C95), unit: unit)
                .offset(x: react)
            block(x: 20, y: 2, w: 11, h: 3, color: Color(hex: 0xF1D36D), unit: unit)
                .offset(x: react)
        default:
            block(x: 13, y: 5, w: 25, h: 3, color: Color(hex: 0xB95D76), unit: unit)
                .offset(x: react)
            block(x: 18, y: 2, w: 14, h: 4, color: Color(hex: 0xE7A068), unit: unit)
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
