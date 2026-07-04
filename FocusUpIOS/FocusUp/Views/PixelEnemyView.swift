import SwiftUI

struct PixelEnemyView: View {
    let enemy: EnemyInstance
    var size: CGFloat = 58

    var body: some View {
        TimelineView(.animation) { timeline in
            let phase = timeline.date.timeIntervalSinceReferenceDate
            let wobble = CGFloat(sin(phase * 7 + Double(enemy.id.uuidString.hashValue % 7)) * 3)
            let unit = size / 10

            ZStack {
                enemyBlocks(kind: enemy.kind, unit: unit)
            }
            .frame(width: size, height: size)
            .offset(y: wobble)
            .scaleEffect(enemy.scale)
            .accessibilityLabel(enemy.kind.rawValue)
        }
    }

    @ViewBuilder
    private func enemyBlocks(kind: EnemyKind, unit: CGFloat) -> some View {
        switch kind {
        case .scrollGoblin:
            block(x: 2, y: 3, w: 6, h: 4, color: kind.color, unit: unit)
            block(x: 1, y: 4, w: 2, h: 2, color: kind.color.opacity(0.88), unit: unit)
            block(x: 7, y: 4, w: 2, h: 2, color: kind.color.opacity(0.88), unit: unit)
            block(x: 3, y: 2, w: 4, h: 1, color: Color(hex: 0x6B4A34), unit: unit)
            block(x: 3, y: 5, w: 1, h: 1, color: Color.pixelInk, unit: unit)
            block(x: 6, y: 5, w: 1, h: 1, color: Color.pixelInk, unit: unit)
            block(x: 7, y: 7, w: 2, h: 2, color: kind.accentColor, unit: unit)
        case .doubtSlime:
            block(x: 2, y: 5, w: 6, h: 3, color: kind.color, unit: unit)
            block(x: 3, y: 4, w: 4, h: 1, color: kind.color, unit: unit)
            block(x: 4, y: 6, w: 1, h: 1, color: Color.pixelInk, unit: unit)
            block(x: 6, y: 6, w: 1, h: 1, color: Color.pixelInk, unit: unit)
            block(x: 3, y: 5, w: 2, h: 1, color: kind.accentColor.opacity(0.55), unit: unit)
        case .notificationBat:
            block(x: 4, y: 4, w: 2, h: 3, color: kind.color, unit: unit)
            block(x: 1, y: 3, w: 3, h: 2, color: kind.color.opacity(0.92), unit: unit)
            block(x: 6, y: 3, w: 3, h: 2, color: kind.color.opacity(0.92), unit: unit)
            block(x: 4, y: 3, w: 1, h: 1, color: kind.accentColor, unit: unit)
            block(x: 5, y: 3, w: 1, h: 1, color: kind.accentColor, unit: unit)
            block(x: 7, y: 1, w: 2, h: 2, color: kind.accentColor, unit: unit)
        case .overthinkingWisp:
            block(x: 4, y: 2, w: 2, h: 2, color: kind.accentColor.opacity(0.88), unit: unit)
            block(x: 3, y: 4, w: 4, h: 3, color: kind.color, unit: unit)
            block(x: 4, y: 7, w: 2, h: 2, color: kind.color.opacity(0.7), unit: unit)
            block(x: 4, y: 5, w: 1, h: 1, color: Color.pixelInk, unit: unit)
            block(x: 6, y: 5, w: 1, h: 1, color: Color.pixelInk, unit: unit)
        }
    }

    private func block(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, color: Color, unit: CGFloat) -> some View {
        Rectangle()
            .fill(color)
            .frame(width: unit * w, height: unit * h)
            .position(x: unit * (x + w / 2), y: unit * (y + h / 2))
    }
}
