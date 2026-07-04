import SwiftUI

struct PixelEnemyView: View {
    let enemy: EnemyInstance
    var size: CGFloat = 64

    var body: some View {
        TimelineView(.animation) { timeline in
            let phase = timeline.date.timeIntervalSinceReferenceDate
            let seed = abs(enemy.id.uuidString.hashValue % 9)
            let frameIndex = Int(phase * 5 + Double(seed)) % 4
            let wobble = CGFloat(sin(phase * 7 + Double(seed)) * 3)
            let frame = EnemySpriteFactory.frame(kind: enemy.kind, frameIndex: frameIndex)

            PixelSpriteView(frame: frame, unit: size / frame.columns)
                .frame(width: size, height: size)
                .offset(y: wobble)
                .scaleEffect(enemy.scale)
                .accessibilityLabel(enemy.kind.rawValue)
        }
    }
}

enum EnemySpriteFactory {
    static func frame(kind: EnemyKind, frameIndex: Int) -> SpriteFrame {
        var pixels: [SpritePixel] = []
        let ink = Color.pixelInk
        let body = kind.color
        let accent = kind.accentColor

        func add(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Color) {
            pixels.append(SpritePixel(x, y, w, h, color))
        }

        switch kind {
        case .scrollGoblin:
            add(5, 15, 10, 2, ink.opacity(0.18))
            add(5, 6, 9, 8, ink)
            add(2, 8, 4, 3, ink)
            add(13, 8, 4, 3, ink)
            add(6, 7, 7, 7, body)
            add(3, 9, 3, 2, body.opacity(0.86))
            add(13, 9, 3, 2, body.opacity(0.86))
            add(7, 4, 5, 3, Color(hex: 0x6B4A34))
            add(8, 9, 1.5, 1.5, ink)
            add(12, 9, 1.5, 1.5, ink)
            add(9, 12, 4, 1.5, Color(hex: 0x4F3327))
            add(12, 12, 5, 4, ink)
            add(13, 12.5, 3.5, 3, Color.pixelParchment)
            add(14, 11.5, 2, 1, accent)
            add(6, 13, 3, 3, body.opacity(0.72))
            add(10, 13, 3, 3, body.opacity(0.72))
            add(6, 16, 2, 1, ink)
            add(12, 16, 2, 1, ink)
        case .doubtSlime:
            let squash: CGFloat = frameIndex == 1 || frameIndex == 3 ? 1 : 0
            add(4, 16, 12, 2, ink.opacity(0.16))
            add(3, 9 + squash, 14, 6 - squash, ink)
            add(5, 6 + squash, 10, 5, ink)
            add(4, 10 + squash, 12, 5, body)
            add(6, 7 + squash, 8, 4, body.opacity(0.96))
            add(7, 8 + squash, 3, 2, accent.opacity(0.64))
            add(8, 12 + squash, 1.5, 1.5, ink)
            add(13, 12 + squash, 1.5, 1.5, ink)
            add(10, 14 + squash, 3, 1, Color.pixelShadow.opacity(0.42))
            add(5, 15, 3, 1, body.opacity(0.7))
            add(14, 15, 3, 1, body.opacity(0.7))
            add(11, 4, 2, 2, accent.opacity(0.72))
            add(13, 3, 1, 1, Color.pixelCream.opacity(0.9))
        case .notificationBat:
            let wingLift: CGFloat = frameIndex == 1 || frameIndex == 3 ? -2 : 1
            add(4, 15, 12, 2, ink.opacity(0.18))
            add(8, 7, 5, 8, ink)
            add(9, 8, 3, 6, body)
            add(2, 7 + wingLift, 7, 5, ink)
            add(1, 8 + wingLift, 6, 3, body.opacity(0.92))
            add(12, 7 + wingLift, 7, 5, ink)
            add(14, 8 + wingLift, 5, 3, body.opacity(0.92))
            add(7, 5, 3, 3, ink)
            add(11, 5, 3, 3, ink)
            add(8, 6, 2, 2, accent)
            add(12, 6, 2, 2, accent)
            add(10, 11, 1, 1, Color.pixelCream)
            add(12, 11, 1, 1, Color.pixelCream)
            add(15, 2, 4, 4, ink)
            add(16, 2.5, 3, 3, accent)
            add(17, 1.5, 2, 1.5, Color.pixelCream)
        case .overthinkingWisp:
            let tail: CGFloat = frameIndex == 1 ? -1 : frameIndex == 3 ? 1 : 0
            add(5, 16, 10, 2, ink.opacity(0.14))
            add(7, 6, 7, 8, ink.opacity(0.88))
            add(6, 8, 9, 7, ink.opacity(0.88))
            add(8, 7, 5, 6, body)
            add(7, 9, 7, 5, body.opacity(0.86))
            add(9, 4, 4, 3, accent.opacity(0.88))
            add(12, 3, 3, 2, accent.opacity(0.64))
            add(9, 10, 1.5, 1.5, ink)
            add(13, 10, 1.5, 1.5, ink)
            add(10, 13, 3, 1, Color.pixelShadow.opacity(0.32))
            add(9 + tail, 14, 5, 3, body.opacity(0.65))
            add(10 + tail * 2, 17, 3, 2, body.opacity(0.44))
            add(4, 7, 2, 2, accent.opacity(0.5))
            add(15, 11, 2, 2, Color.pixelCream.opacity(0.72))
        }

        return SpriteFrame(columns: 20, rows: 20, pixels: pixels)
    }
}
