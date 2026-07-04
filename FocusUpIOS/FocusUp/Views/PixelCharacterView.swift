import SwiftUI

struct SpritePixel {
    let x: CGFloat
    let y: CGFloat
    let w: CGFloat
    let h: CGFloat
    let color: Color

    init(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Color) {
        self.x = x
        self.y = y
        self.w = w
        self.h = h
        self.color = color
    }
}

struct SpriteFrame {
    let columns: CGFloat
    let rows: CGFloat
    let pixels: [SpritePixel]

    init(columns: CGFloat = 64, rows: CGFloat = 64, pixels: [SpritePixel]) {
        self.columns = columns
        self.rows = rows
        self.pixels = pixels
    }
}

struct PixelSpriteView: View {
    let frame: SpriteFrame
    let unit: CGFloat

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(Array(frame.pixels.enumerated()), id: \.offset) { _, pixel in
                Rectangle()
                    .fill(pixel.color)
                    .frame(width: max(1, unit * pixel.w), height: max(1, unit * pixel.h))
                    .offset(x: unit * pixel.x, y: unit * pixel.y)
            }
        }
        .frame(width: unit * frame.columns, height: unit * frame.rows, alignment: .topLeading)
    }
}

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
            let frameIndex = isWalking ? Int(time * 6.5) % 4 : 0
            let idleBreath = isWalking ? 0 : CGFloat(sin(time * 2.0) * 1.1)
            let stepBob = isWalking && (frameIndex == 1 || frameIndex == 3) ? CGFloat(-2.4) : 0
            let reactShake = isReacting ? CGFloat(sin(time * 18) * 1.8) : 0
            let jumpOffset = jumpOffset(at: timeline.date)
            let frame = CharacterSpriteFactory.frame(
                characterClass: characterClass,
                bodyStyle: bodyStyle,
                equippedItems: equippedItems,
                frameIndex: frameIndex,
                isReacting: isReacting
            )
            let unit = size / frame.columns

            ZStack {
                if let trail = equipped(.walkingTrails) {
                    PixelTrail(visualKey: trail.visualKey, phase: time)
                        .offset(y: size * 0.34)
                }

                if let pet = equipped(.pets) {
                    PixelPet(visualKey: pet.visualKey, phase: time, unit: unit)
                        .offset(x: -size * 0.38, y: size * 0.23)
                }

                PixelSpriteView(frame: frame, unit: unit)
                    .offset(x: reactShake, y: idleBreath + stepBob + jumpOffset)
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

    private func jumpOffset(at date: Date) -> CGFloat {
        guard let jumpStartedAt else { return 0 }
        let elapsed = date.timeIntervalSince(jumpStartedAt)
        guard elapsed < 0.68 else { return 0 }
        return -CGFloat(sin((elapsed / 0.68) * .pi) * 42)
    }
}

enum CharacterSpriteFactory {
    static func frame(
        characterClass: CharacterClassModel,
        bodyStyle: CharacterBodyStyle,
        equippedItems: [ShopItemModel],
        frameIndex: Int,
        isReacting: Bool
    ) -> SpriteFrame {
        let palette = characterClass.palette
        let cloak = cloakColor(defaultColor: palette.cloak, equippedItems: equippedItems)
        let armor = armorColor(defaultColor: palette.tunic, equippedItems: equippedItems)
        let hair = Color(hex: 0x68432E)
        let hairDark = Color(hex: 0x3D2A24)
        let skin = palette.skin
        let boot = Color(hex: 0x4B3328)
        let leather = Color(hex: 0x7D5434)
        let ink = Color.pixelInk
        let step = stepOffsets(frameIndex)
        var pixels: [SpritePixel] = []

        func add(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Color) {
            pixels.append(SpritePixel(x, y, w, h, color))
        }

        add(18, 59, 31, 3, ink.opacity(0.22))
        add(21, 58, 23, 2, ink.opacity(0.14))

        drawCape(&pixels, cloak: cloak, ink: ink, frameIndex: frameIndex)
        drawLegs(&pixels, step: step, boot: boot, leather: leather, trim: palette.trim, ink: ink)
        drawBody(&pixels, characterClass: characterClass, armor: armor, cloak: cloak, trim: palette.trim, accent: palette.accent, skin: skin, leather: leather, ink: ink)
        drawArms(&pixels, step: step, cloak: cloak, skin: skin, leather: leather, ink: ink)
        drawHead(&pixels, bodyStyle: bodyStyle, skin: skin, hair: hair, hairDark: hairDark, trim: palette.trim, ink: ink, frameIndex: frameIndex)
        drawClassDetails(&pixels, characterClass: characterClass, frameIndex: frameIndex, cloak: cloak, armor: armor, trim: palette.trim, accent: palette.accent, skin: skin, leather: leather, ink: ink)
        drawEquippedDetails(&pixels, equippedItems: equippedItems, frameIndex: frameIndex, trim: palette.trim, accent: palette.accent, ink: ink)

        if isReacting {
            add(48, 11, 2, 7, palette.accent)
            add(48, 20, 2, 2, Color.pixelCream)
            add(44, 9, 2, 2, Color.pixelGold)
        }

        return SpriteFrame(pixels: pixels)
    }

    private static func stepOffsets(_ frameIndex: Int) -> (left: CGFloat, right: CGFloat, armLeft: CGFloat, armRight: CGFloat, cape: CGFloat) {
        switch frameIndex % 4 {
        case 1:
            return (-2, 2, 2, -2, -1)
        case 3:
            return (2, -2, -2, 2, 1)
        default:
            return (0, 0, 0, 0, 0)
        }
    }

    private static func drawCape(_ pixels: inout [SpritePixel], cloak: Color, ink: Color, frameIndex: Int) {
        let flap: CGFloat = frameIndex == 1 ? -1 : frameIndex == 3 ? 1 : 0
        append(&pixels, 22 + flap, 20, 22, 4, ink)
        append(&pixels, 18 + flap, 24, 30, 16, ink)
        append(&pixels, 16 + flap, 38, 34, 13, ink)
        append(&pixels, 20 + flap, 51, 28, 5, ink)
        append(&pixels, 23 + flap, 21, 20, 4, cloak.opacity(0.95))
        append(&pixels, 19 + flap, 25, 28, 16, cloak)
        append(&pixels, 18 + flap, 40, 30, 10, cloak.opacity(0.92))
        append(&pixels, 21 + flap, 50, 23, 5, cloak.opacity(0.82))
        append(&pixels, 22 + flap, 26, 3, 23, Color.white.opacity(0.12))
        append(&pixels, 43 + flap, 27, 3, 20, Color.pixelShadow.opacity(0.18))
        append(&pixels, 29 + flap, 50, 2, 5, ink.opacity(0.28))
        append(&pixels, 36 + flap, 50, 2, 4, ink.opacity(0.18))
    }

    private static func drawLegs(_ pixels: inout [SpritePixel], step: (left: CGFloat, right: CGFloat, armLeft: CGFloat, armRight: CGFloat, cape: CGFloat), boot: Color, leather: Color, trim: Color, ink: Color) {
        append(&pixels, 23 + step.left, 42, 7, 13, ink)
        append(&pixels, 24 + step.left, 43, 5, 11, leather)
        append(&pixels, 21 + step.left, 54, 10, 4, ink)
        append(&pixels, 22 + step.left, 54, 8, 3, boot)
        append(&pixels, 25 + step.left, 45, 3, 3, trim.opacity(0.42))

        append(&pixels, 35 + step.right, 42, 7, 13, ink)
        append(&pixels, 36 + step.right, 43, 5, 11, leather.opacity(0.9))
        append(&pixels, 34 + step.right, 54, 10, 4, ink)
        append(&pixels, 35 + step.right, 54, 8, 3, boot)
        append(&pixels, 37 + step.right, 45, 3, 3, trim.opacity(0.32))
    }

    private static func drawBody(_ pixels: inout [SpritePixel], characterClass: CharacterClassModel, armor: Color, cloak: Color, trim: Color, accent: Color, skin: Color, leather: Color, ink: Color) {
        append(&pixels, 21, 25, 25, 19, ink)
        append(&pixels, 23, 24, 21, 5, ink)
        append(&pixels, 22, 26, 23, 17, armor)
        append(&pixels, 24, 25, 18, 4, armor.opacity(0.9))
        append(&pixels, 24, 29, 6, 12, Color.white.opacity(0.12))
        append(&pixels, 39, 29, 4, 12, Color.pixelShadow.opacity(0.16))
        append(&pixels, 22, 36, 24, 4, ink)
        append(&pixels, 23, 36, 22, 3, leather)
        append(&pixels, 31, 36, 5, 3, trim)
        append(&pixels, 25, 40, 17, 5, ink)
        append(&pixels, 26, 40, 15, 4, cloak.opacity(0.78))
        append(&pixels, 34, 31, 7, 7, ink)
        append(&pixels, 35, 32, 5, 5, Color(hex: 0xB68152))
        append(&pixels, 36, 33, 3, 2, Color.pixelParchment)

        switch characterClass {
        case .mage:
            append(&pixels, 26, 30, 14, 3, trim.opacity(0.9))
            append(&pixels, 30, 32, 6, 5, accent)
        case .rogue:
            append(&pixels, 22, 30, 23, 3, Color(hex: 0x355B49))
            append(&pixels, 28, 28, 11, 2, accent.opacity(0.78))
        case .knight:
            append(&pixels, 24, 27, 18, 10, Color(hex: 0xC8D4D3))
            append(&pixels, 27, 29, 12, 2, Color.white.opacity(0.28))
            append(&pixels, 24, 35, 18, 3, Color(hex: 0x8797A0))
        case .ranger:
            append(&pixels, 24, 28, 18, 3, Color(hex: 0x597A4D))
            append(&pixels, 28, 30, 9, 8, accent.opacity(0.82))
            append(&pixels, 26, 34, 4, 3, Color.pixelParchment)
        }
    }

    private static func drawArms(_ pixels: inout [SpritePixel], step: (left: CGFloat, right: CGFloat, armLeft: CGFloat, armRight: CGFloat, cape: CGFloat), cloak: Color, skin: Color, leather: Color, ink: Color) {
        append(&pixels, 15, 27 + step.armLeft, 9, 14, ink)
        append(&pixels, 16, 28 + step.armLeft, 7, 11, cloak.opacity(0.92))
        append(&pixels, 17, 39 + step.armLeft, 6, 4, ink)
        append(&pixels, 18, 39 + step.armLeft, 4, 3, skin)

        append(&pixels, 44, 27 + step.armRight, 8, 14, ink)
        append(&pixels, 45, 28 + step.armRight, 6, 11, cloak.opacity(0.84))
        append(&pixels, 44, 39 + step.armRight, 6, 4, ink)
        append(&pixels, 45, 39 + step.armRight, 4, 3, skin)

        append(&pixels, 17, 31 + step.armLeft, 3, 6, Color.white.opacity(0.08))
        append(&pixels, 49, 31 + step.armRight, 2, 6, Color.pixelShadow.opacity(0.12))
        append(&pixels, 45, 38 + step.armRight, 5, 2, leather.opacity(0.72))
    }

    private static func drawHead(_ pixels: inout [SpritePixel], bodyStyle: CharacterBodyStyle, skin: Color, hair: Color, hairDark: Color, trim: Color, ink: Color, frameIndex: Int) {
        let sway: CGFloat = frameIndex == 1 ? 1 : frameIndex == 3 ? -1 : 0

        append(&pixels, 24 + sway, 8, 20, 4, ink)
        append(&pixels, 21 + sway, 12, 26, 11, ink)
        append(&pixels, 22 + sway, 23, 24, 5, ink)
        append(&pixels, 23 + sway, 13, 22, 10, skin)
        append(&pixels, 25 + sway, 23, 18, 4, skin.opacity(0.96))
        append(&pixels, 21 + sway, 17, 3, 5, skin.opacity(0.85))
        append(&pixels, 44 + sway, 17, 3, 5, skin.opacity(0.78))
        append(&pixels, 26 + sway, 17, 2, 3, ink)
        append(&pixels, 39 + sway, 17, 2, 3, ink)
        append(&pixels, 32 + sway, 19, 2, 2, Color(hex: 0xC98672))
        append(&pixels, 30 + sway, 23, 8, 1.5, Color(hex: 0x9A5F52))
        append(&pixels, 23 + sway, 21, 3, 1.5, Color(hex: 0xE49C8E))
        append(&pixels, 42 + sway, 21, 3, 1.5, Color(hex: 0xE49C8E))

        switch bodyStyle {
        case .boy:
            append(&pixels, 23 + sway, 7, 21, 5, hairDark)
            append(&pixels, 20 + sway, 11, 27, 5, hair)
            append(&pixels, 21 + sway, 15, 6, 7, hairDark)
            append(&pixels, 41 + sway, 14, 5, 7, hairDark)
            append(&pixels, 28 + sway, 10, 6, 7, hair)
            append(&pixels, 35 + sway, 11, 5, 5, hair.opacity(0.86))
            append(&pixels, 26 + sway, 8, 9, 2, Color(hex: 0x8B5C3D))
        case .girl:
            append(&pixels, 23 + sway, 6, 21, 6, hairDark)
            append(&pixels, 20 + sway, 10, 27, 6, hair)
            append(&pixels, 18 + sway, 14, 8, 18, hairDark)
            append(&pixels, 42 + sway, 14, 7, 18, hairDark.opacity(0.95))
            append(&pixels, 21 + sway, 17, 4, 13, hair)
            append(&pixels, 44 + sway, 18, 4, 11, hair.opacity(0.9))
            append(&pixels, 28 + sway, 8, 9, 3, Color(hex: 0x8B5C3D))
            append(&pixels, 31 + sway, 6, 6, 2, trim)
            append(&pixels, 46 + sway, 29, 4, 6, hair.opacity(0.78))
        }
    }

    private static func drawClassDetails(_ pixels: inout [SpritePixel], characterClass: CharacterClassModel, frameIndex: Int, cloak: Color, armor: Color, trim: Color, accent: Color, skin: Color, leather: Color, ink: Color) {
        let handBob: CGFloat = frameIndex == 1 ? -1 : frameIndex == 3 ? 1 : 0

        switch characterClass {
        case .mage:
            append(&pixels, 18, 11, 30, 4, ink)
            append(&pixels, 20, 10, 26, 4, cloak.opacity(0.95))
            append(&pixels, 24, 7, 18, 4, ink)
            append(&pixels, 25, 6, 16, 4, cloak)
            append(&pixels, 31, 4, 5, 3, trim)
            append(&pixels, 51, 18 + handBob, 3, 27, ink)
            append(&pixels, 52, 18 + handBob, 1.5, 25, Color(hex: 0x6D4B32))
            append(&pixels, 49, 15 + handBob, 7, 5, trim)
            append(&pixels, 51, 13 + handBob, 3, 3, accent)
            append(&pixels, 13, 35 - handBob, 7, 6, ink)
            append(&pixels, 14, 36 - handBob, 5, 4, Color.pixelParchment)
        case .rogue:
            append(&pixels, 20, 9, 28, 7, ink)
            append(&pixels, 22, 9, 24, 6, cloak.opacity(0.95))
            append(&pixels, 24, 13, 20, 3, Color.pixelShadow.opacity(0.34))
            append(&pixels, 15, 37 + handBob, 11, 3, ink)
            append(&pixels, 14, 38 + handBob, 9, 2, Color(hex: 0xD9D0B1))
            append(&pixels, 38, 38, 8, 6, Color(hex: 0x8D5A37))
            append(&pixels, 39, 39, 5, 3, Color.pixelGold.opacity(0.8))
        case .knight:
            append(&pixels, 22, 7, 24, 7, ink)
            append(&pixels, 23, 8, 22, 5, Color(hex: 0xB9C7C9))
            append(&pixels, 30, 5, 8, 4, trim)
            append(&pixels, 15, 31 + handBob, 10, 13, ink)
            append(&pixels, 16, 32 + handBob, 8, 11, Color(hex: 0x86AFCB))
            append(&pixels, 18, 34 + handBob, 4, 5, Color(hex: 0xD8E1E2))
            append(&pixels, 51, 24 - handBob, 2, 24, ink)
            append(&pixels, 51.5, 24 - handBob, 1, 22, Color(hex: 0xCAD6D6))
            append(&pixels, 49, 22 - handBob, 6, 3, trim)
        case .ranger:
            append(&pixels, 20, 8, 27, 5, ink)
            append(&pixels, 21, 7, 25, 5, cloak)
            append(&pixels, 39, 8, 7, 3, trim)
            append(&pixels, 45, 25 + handBob, 5, 22, ink)
            append(&pixels, 46, 26 + handBob, 3, 20, Color(hex: 0x6F4A30))
            append(&pixels, 49, 29 + handBob, 2, 13, Color.pixelParchment.opacity(0.82))
            append(&pixels, 15, 28 - handBob, 3, 21, ink)
            append(&pixels, 16, 29 - handBob, 1.5, 19, Color(hex: 0x9B6A3D))
            append(&pixels, 12, 33 - handBob, 8, 2, trim)
        }
    }

    private static func drawEquippedDetails(_ pixels: inout [SpritePixel], equippedItems: [ShopItemModel], frameIndex: Int, trim: Color, accent: Color, ink: Color) {
        let handBob: CGFloat = frameIndex == 1 ? -1 : frameIndex == 3 ? 1 : 0

        if let hat = equipped(.hats, in: equippedItems) {
            switch hat.visualKey {
            case "hat-moon":
                append(&pixels, 19, 6, 30, 3, ink)
                append(&pixels, 21, 5, 26, 3, Color(hex: 0x465C95))
                append(&pixels, 30, 2, 9, 4, Color(hex: 0xF1D36D))
            default:
                append(&pixels, 18, 6, 32, 3, ink)
                append(&pixels, 20, 5, 28, 3, Color(hex: 0xB95D76))
                append(&pixels, 28, 2, 12, 4, Color(hex: 0xE7A068))
            }
        }

        if equipped(.weapons, in: equippedItems)?.visualKey == "weapon-lantern" {
            append(&pixels, 51, 24 + handBob, 2, 18, ink)
            append(&pixels, 51.5, 24 + handBob, 1, 16, Color(hex: 0x5D4432))
            append(&pixels, 47, 40 + handBob, 9, 8, ink)
            append(&pixels, 48, 41 + handBob, 7, 6, Color(hex: 0xF1C35B))
            append(&pixels, 50, 42 + handBob, 3, 3, Color(hex: 0xFFF1A8))
        }

        if let armor = equipped(.armor, in: equippedItems), armor.visualKey == "armor-tea" {
            append(&pixels, 27, 28, 14, 2, Color.white.opacity(0.22))
            append(&pixels, 30, 31, 8, 4, accent.opacity(0.5))
        }

        if equipped(.cloaks, in: equippedItems)?.visualKey == "cloak-star" {
            append(&pixels, 21, 30, 2, 2, trim)
            append(&pixels, 44, 35, 2, 2, Color.pixelCream)
            append(&pixels, 36, 47, 2, 2, accent)
        }
    }

    private static func cloakColor(defaultColor: Color, equippedItems: [ShopItemModel]) -> Color {
        guard let item = equipped(.cloaks, in: equippedItems) else { return defaultColor }
        switch item.visualKey {
        case "cloak-moss":
            return Color(hex: 0x557F4E)
        case "cloak-star":
            return Color(hex: 0x4F528D)
        default:
            return defaultColor
        }
    }

    private static func armorColor(defaultColor: Color, equippedItems: [ShopItemModel]) -> Color {
        guard let item = equipped(.armor, in: equippedItems) else { return defaultColor }
        switch item.visualKey {
        case "armor-tea":
            return Color(hex: 0x9ABD72)
        case "armor-acorn":
            return Color(hex: 0xC18A55)
        default:
            return defaultColor
        }
    }

    private static func equipped(_ category: ShopCategory, in items: [ShopItemModel]) -> ShopItemModel? {
        items.first { $0.category == category && $0.isEquipped }
    }

    private static func append(_ pixels: inout [SpritePixel], _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Color) {
        pixels.append(SpritePixel(x, y, w, h, color))
    }
}

private struct PixelTrail: View {
    let visualKey: String
    let phase: TimeInterval

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<6, id: \.self) { index in
                let alpha = 0.15 + 0.11 * Double(index)
                Rectangle()
                    .fill(visualKey == "trail-firefly" ? Color.pixelGold : Color.pixelMint)
                    .frame(width: 6, height: 6)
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
        ZStack(alignment: .topLeading) {
            if visualKey == "pet-sprout" {
                block(1, 4, 5, 3, Color.pixelInk)
                block(2, 4, 3, 3, Color(hex: 0x79B863))
                block(3, 1, 2, 3, Color(hex: 0xF4D66D))
                block(3, 5, 1, 1, Color.pixelInk)
                block(5, 5, 1, 1, Color.pixelInk)
            } else {
                block(1, 3, 6, 4, Color.pixelInk)
                block(2, 3, 4, 4, Color(hex: 0xF2D789))
                block(3, 1, 3, 2, Color(hex: 0xE4B768))
                block(3, 5, 1, 1, Color.pixelInk)
                block(5, 5, 1, 1, Color.pixelInk)
            }
        }
        .frame(width: unit * 8, height: unit * 8)
        .offset(y: hop)
    }

    private func block(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Color) -> some View {
        Rectangle()
            .fill(color)
            .frame(width: unit * w, height: unit * h)
            .offset(x: unit * x, y: unit * y)
    }
}
