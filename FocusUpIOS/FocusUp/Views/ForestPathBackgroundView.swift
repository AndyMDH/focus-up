import SwiftUI

struct ForestPathBackgroundView: View {
    let zone: ZoneModel?
    let isQuestActive: Bool
    let equippedBackground: ShopItemModel?

    var body: some View {
        TimelineView(.animation) { timeline in
            FantasyTileMapView(
                palette: TilePalette(zoneKey: zone?.paletteKey, backgroundKey: equippedBackground?.visualKey),
                phase: timeline.date.timeIntervalSinceReferenceDate,
                isQuestActive: isQuestActive
            )
        }
    }
}

struct FantasyTileMapView: View {
    let palette: TilePalette
    let phase: TimeInterval
    let isQuestActive: Bool

    private let columns = 20
    private let rows = 28

    var body: some View {
        GeometryReader { proxy in
            Canvas(opaque: true) { context, size in
                let tile = CGSize(width: size.width / CGFloat(columns), height: size.height / CGFloat(rows))
                drawSky(context: &context, size: size)
                drawDistantWorld(context: &context, size: size, tile: tile)
                drawTerrain(context: &context, size: size, tile: tile)
                drawPathDetails(context: &context, size: size, tile: tile)
                drawWaterShimmer(context: &context, size: size, tile: tile)
                drawBackObjects(context: &context, size: size, tile: tile)
                drawProps(context: &context, size: size, tile: tile)
                drawForeground(context: &context, size: size, tile: tile)
                drawMagic(context: &context, size: size, tile: tile)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
    }

    private func drawSky(context: inout GraphicsContext, size: CGSize) {
        let bands: [(CGFloat, Color)] = [
            (0.00, palette.skyTop),
            (0.16, palette.skyMid),
            (0.30, palette.skyLow),
            (0.42, palette.treeMist)
        ]

        for index in 0..<bands.count {
            let start = bands[index].0 * size.height
            let end = (index + 1 < bands.count ? bands[index + 1].0 : 0.48) * size.height
            drawRect(context: &context, color: bands[index].1, rect: CGRect(x: 0, y: start, width: size.width, height: end - start))
        }

        for index in 0..<14 {
            let x = CGFloat((index * 47) % 390) / 390 * size.width
            let y = CGFloat(18 + (index * 23) % 86)
            let alpha = index.isMultiple(of: 3) ? 0.42 : 0.24
            drawRect(context: &context, color: Color.pixelCream.opacity(alpha), rect: CGRect(x: x, y: y, width: 3, height: 3))
        }
    }

    private func drawDistantWorld(context: inout GraphicsContext, size: CGSize, tile: CGSize) {
        let baseY = tile.height * 7.3
        drawPixelHill(context: &context, points: [
            CGPoint(x: -tile.width, y: baseY + tile.height),
            CGPoint(x: tile.width * 3, y: baseY - tile.height * 1.1),
            CGPoint(x: tile.width * 7, y: baseY + tile.height * 0.35),
            CGPoint(x: tile.width * 11, y: baseY - tile.height * 1.55),
            CGPoint(x: tile.width * 15, y: baseY + tile.height * 0.2),
            CGPoint(x: size.width + tile.width, y: baseY - tile.height * 0.8)
        ], color: palette.distantHill)

        drawPixelHill(context: &context, points: [
            CGPoint(x: -tile.width, y: baseY + tile.height * 2.4),
            CGPoint(x: tile.width * 4, y: baseY + tile.height * 0.2),
            CGPoint(x: tile.width * 8, y: baseY + tile.height * 1.3),
            CGPoint(x: tile.width * 13, y: baseY - tile.height * 0.25),
            CGPoint(x: size.width + tile.width, y: baseY + tile.height * 1.8)
        ], color: palette.nearHill)

        drawCottage(context: &context, tile: tile, column: 2.4, row: 5.5)
        drawTower(context: &context, tile: tile, column: 14.2, row: 4.4)
        drawRuins(context: &context, tile: tile, column: 10.2, row: 6.1)
    }

    private func drawTerrain(context: inout GraphicsContext, size: CGSize, tile: CGSize) {
        for row in 7..<rows {
            for column in 0..<columns {
                let tileKind = ForestPathTileSet.tileKind(column: column, row: row)
                let rect = tileRect(column: column, row: row, tile: tile)
                drawTile(context: &context, kind: tileKind, rect: rect, column: column, row: row)
            }
        }
    }

    private func drawPathDetails(context: inout GraphicsContext, size: CGSize, tile: CGSize) {
        for point in ForestPathTileSet.steppingStones {
            let rect = tileRect(column: point.x, row: point.y, tile: tile).insetBy(dx: tile.width * 0.14, dy: tile.height * 0.18)
            drawRect(context: &context, color: Color.pixelInk.opacity(0.18), rect: rect.offsetBy(dx: 2, dy: 3))
            drawRect(context: &context, color: palette.stoneDark, rect: rect)
            drawRect(context: &context, color: palette.stoneLight, rect: rect.insetBy(dx: tile.width * 0.12, dy: tile.height * 0.18))
        }

        for column in 5...8 {
            let rect = tileRect(column: column, row: 15, tile: tile)
            drawRect(context: &context, color: Color.pixelInk.opacity(0.18), rect: rect.offsetBy(dx: 0, dy: tile.height * 0.12))
            drawRect(context: &context, color: palette.woodDark, rect: rect.insetBy(dx: 0, dy: tile.height * 0.22))
            drawRect(context: &context, color: palette.wood, rect: rect.insetBy(dx: 0, dy: tile.height * 0.30))
            if column != 8 {
                drawRect(context: &context, color: Color.pixelInk.opacity(0.28), rect: CGRect(x: rect.maxX - 2, y: rect.minY + tile.height * 0.24, width: 2, height: tile.height * 0.48))
            }
        }
    }

    private func drawWaterShimmer(context: inout GraphicsContext, size: CGSize, tile: CGSize) {
        let shimmer = CGFloat(phase.truncatingRemainder(dividingBy: 1.4) / 1.4)
        for row in 12...19 {
            for column in 2...7 where ForestPathTileSet.isWater(column: column, row: row) {
                let rect = tileRect(column: column, row: row, tile: tile)
                let x = rect.minX + CGFloat((column + row) % 3) * tile.width * 0.25 + shimmer * tile.width * 0.45
                drawRect(context: &context, color: Color.white.opacity(0.34), rect: CGRect(x: x, y: rect.midY - 1, width: tile.width * 0.34, height: 2))
                if (column + row).isMultiple(of: 2) {
                    drawRect(context: &context, color: palette.waterFoam.opacity(0.36), rect: CGRect(x: rect.minX + tile.width * 0.12, y: rect.maxY - 4, width: tile.width * 0.42, height: 2))
                }
            }
        }
    }

    private func drawBackObjects(context: inout GraphicsContext, size: CGSize, tile: CGSize) {
        for object in ForestPathTileSet.backObjects {
            switch object.kind {
            case .tree:
                drawTree(context: &context, tile: tile, column: object.column, row: object.row, scale: object.scale)
            case .bush:
                drawBush(context: &context, tile: tile, column: object.column, row: object.row, scale: object.scale)
            default:
                break
            }
        }
    }

    private func drawProps(context: inout GraphicsContext, size: CGSize, tile: CGSize) {
        for object in ForestPathTileSet.props {
            switch object.kind {
            case .tree:
                drawTree(context: &context, tile: tile, column: object.column, row: object.row, scale: object.scale)
            case .bush:
                drawBush(context: &context, tile: tile, column: object.column, row: object.row, scale: object.scale)
            case .mushroom:
                drawMushroom(context: &context, tile: tile, column: object.column, row: object.row, scale: object.scale)
            case .flower:
                drawFlower(context: &context, tile: tile, column: object.column, row: object.row, scale: object.scale, color: object.color ?? palette.flowerPink)
            case .rock:
                drawRock(context: &context, tile: tile, column: object.column, row: object.row, scale: object.scale)
            case .log:
                drawLog(context: &context, tile: tile, column: object.column, row: object.row, scale: object.scale)
            case .sign:
                drawSignpost(context: &context, tile: tile, column: object.column, row: object.row)
            case .lantern:
                drawLantern(context: &context, tile: tile, column: object.column, row: object.row)
            case .shrine:
                drawShrine(context: &context, tile: tile, column: object.column, row: object.row)
            case .crystal:
                drawCrystal(context: &context, tile: tile, column: object.column, row: object.row)
            }
        }
    }

    private func drawForeground(context: inout GraphicsContext, size: CGSize, tile: CGSize) {
        for object in ForestPathTileSet.foregroundObjects {
            switch object.kind {
            case .tree:
                drawTree(context: &context, tile: tile, column: object.column, row: object.row, scale: object.scale)
            case .bush:
                drawBush(context: &context, tile: tile, column: object.column, row: object.row, scale: object.scale)
            case .flower:
                drawFlower(context: &context, tile: tile, column: object.column, row: object.row, scale: object.scale, color: object.color ?? palette.flowerGold)
            case .rock:
                drawRock(context: &context, tile: tile, column: object.column, row: object.row, scale: object.scale)
            default:
                break
            }
        }
    }

    private func drawMagic(context: inout GraphicsContext, size: CGSize, tile: CGSize) {
        let glow = 0.35 + sin(phase * 2.4) * 0.18
        drawRect(context: &context, color: palette.magic.opacity(glow), rect: CGRect(x: tile.width * 13.1, y: tile.height * 17.2, width: tile.width * 0.36, height: tile.height * 0.36))
        drawRect(context: &context, color: Color.white.opacity(glow), rect: CGRect(x: tile.width * 13.23, y: tile.height * 17.06, width: 2, height: 2))

        for index in 0..<10 {
            let cycle = (phase * 0.7 + Double(index) * 0.19).truncatingRemainder(dividingBy: 1)
            let x = tile.width * CGFloat(3 + (index * 5) % 14) + CGFloat(index % 2) * tile.width * 0.25
            let y = tile.height * CGFloat(9 + (index * 7) % 14) - CGFloat(cycle) * 10
            let alpha = isQuestActive ? 0.35 + cycle * 0.45 : 0.16 + cycle * 0.24
            drawRect(context: &context, color: index.isMultiple(of: 2) ? palette.firefly.opacity(alpha) : palette.magic.opacity(alpha), rect: CGRect(x: x, y: y, width: 3, height: 3))
        }
    }

    private func drawTile(context: inout GraphicsContext, kind: TileKind, rect: CGRect, column: Int, row: Int) {
        switch kind {
        case .grass:
            drawRect(context: &context, color: variation(base: palette.grass, column: column, row: row, amount: 0.035), rect: rect)
            drawGrassDetails(context: &context, rect: rect, column: column, row: row)
        case .deepGrass:
            drawRect(context: &context, color: variation(base: palette.deepGrass, column: column, row: row, amount: 0.04), rect: rect)
            drawGrassDetails(context: &context, rect: rect, column: column + 2, row: row)
        case .path:
            drawRect(context: &context, color: variation(base: palette.path, column: column, row: row, amount: 0.045), rect: rect)
            drawRect(context: &context, color: palette.pathLight.opacity(0.45), rect: CGRect(x: rect.minX + rect.width * 0.12, y: rect.minY + rect.height * 0.16, width: rect.width * 0.32, height: 2))
            if (column + row).isMultiple(of: 3) {
                drawRect(context: &context, color: palette.pathPebble.opacity(0.52), rect: CGRect(x: rect.minX + rect.width * 0.58, y: rect.minY + rect.height * 0.58, width: rect.width * 0.18, height: 3))
            }
        case .pathEdge:
            drawRect(context: &context, color: palette.pathEdge, rect: rect)
            drawRect(context: &context, color: palette.grassShadow.opacity(0.7), rect: CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: 3))
        case .water:
            drawRect(context: &context, color: palette.waterDark, rect: rect)
            drawRect(context: &context, color: palette.water, rect: rect.insetBy(dx: 0, dy: rect.height * 0.12))
            drawRect(context: &context, color: palette.waterLight.opacity(0.44), rect: CGRect(x: rect.minX, y: rect.minY + rect.height * 0.18, width: rect.width, height: 2))
        case .waterBank:
            drawRect(context: &context, color: palette.mud, rect: rect)
            drawRect(context: &context, color: palette.grass.opacity(0.82), rect: rect.insetBy(dx: 0, dy: rect.height * 0.18))
        case .stone:
            drawRect(context: &context, color: palette.stoneDark, rect: rect)
            drawRect(context: &context, color: palette.stoneLight, rect: rect.insetBy(dx: rect.width * 0.12, dy: rect.height * 0.2))
        }
    }

    private func drawGrassDetails(context: inout GraphicsContext, rect: CGRect, column: Int, row: Int) {
        let seed = abs(column * 73 + row * 37)
        if seed % 2 == 0 {
            drawRect(context: &context, color: palette.grassLight.opacity(0.42), rect: CGRect(x: rect.minX + rect.width * 0.15, y: rect.minY + rect.height * 0.26, width: 3, height: rect.height * 0.28))
        }
        if seed % 3 == 0 {
            drawRect(context: &context, color: palette.grassShadow.opacity(0.38), rect: CGRect(x: rect.minX + rect.width * 0.58, y: rect.minY + rect.height * 0.62, width: rect.width * 0.24, height: 2))
        }
        if seed % 7 == 0 {
            drawRect(context: &context, color: palette.flowerPink.opacity(0.78), rect: CGRect(x: rect.minX + rect.width * 0.66, y: rect.minY + rect.height * 0.32, width: 3, height: 3))
        }
        if seed % 11 == 0 {
            drawRect(context: &context, color: palette.flowerGold.opacity(0.8), rect: CGRect(x: rect.minX + rect.width * 0.28, y: rect.minY + rect.height * 0.66, width: 3, height: 3))
        }
    }

    private func drawTree(context: inout GraphicsContext, tile: CGSize, column: CGFloat, row: CGFloat, scale: CGFloat) {
        let x = column * tile.width
        let y = row * tile.height
        let w = tile.width * 2.15 * scale
        let h = tile.height * 4.15 * scale
        drawRect(context: &context, color: Color.pixelInk.opacity(0.20), rect: CGRect(x: x + w * 0.1, y: y + h * 0.78, width: w * 0.75, height: h * 0.16))
        drawRect(context: &context, color: palette.trunkDark, rect: CGRect(x: x + w * 0.40, y: y + h * 0.56, width: w * 0.22, height: h * 0.34))
        drawRect(context: &context, color: palette.trunk, rect: CGRect(x: x + w * 0.46, y: y + h * 0.58, width: w * 0.10, height: h * 0.28))
        drawLeafCluster(context: &context, x: x + w * 0.15, y: y + h * 0.02, w: w * 0.70, h: h * 0.30, color: palette.treeDark, highlight: palette.treeLight)
        drawLeafCluster(context: &context, x: x + w * 0.02, y: y + h * 0.22, w: w * 0.96, h: h * 0.34, color: palette.tree, highlight: palette.treeLight)
        drawLeafCluster(context: &context, x: x + w * 0.12, y: y + h * 0.44, w: w * 0.78, h: h * 0.25, color: palette.treeDark, highlight: palette.tree)
    }

    private func drawLeafCluster(context: inout GraphicsContext, x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, color: Color, highlight: Color) {
        drawRect(context: &context, color: Color.pixelInk.opacity(0.18), rect: CGRect(x: x - 2, y: y + 2, width: w + 4, height: h))
        drawRect(context: &context, color: color, rect: CGRect(x: x, y: y + h * 0.22, width: w, height: h * 0.58))
        drawRect(context: &context, color: color, rect: CGRect(x: x + w * 0.14, y: y, width: w * 0.72, height: h))
        drawRect(context: &context, color: highlight.opacity(0.7), rect: CGRect(x: x + w * 0.18, y: y + h * 0.16, width: w * 0.18, height: h * 0.20))
        drawRect(context: &context, color: Color.pixelInk.opacity(0.12), rect: CGRect(x: x + w * 0.62, y: y + h * 0.58, width: w * 0.18, height: h * 0.16))
    }

    private func drawBush(context: inout GraphicsContext, tile: CGSize, column: CGFloat, row: CGFloat, scale: CGFloat) {
        let rect = CGRect(x: column * tile.width, y: row * tile.height, width: tile.width * 1.45 * scale, height: tile.height * 1.0 * scale)
        drawRect(context: &context, color: Color.pixelInk.opacity(0.15), rect: rect.offsetBy(dx: 1, dy: 4))
        drawRect(context: &context, color: palette.bushDark, rect: CGRect(x: rect.minX, y: rect.midY - rect.height * 0.18, width: rect.width, height: rect.height * 0.54))
        drawRect(context: &context, color: palette.bush, rect: CGRect(x: rect.minX + rect.width * 0.14, y: rect.minY, width: rect.width * 0.72, height: rect.height * 0.78))
        drawRect(context: &context, color: palette.grassLight.opacity(0.5), rect: CGRect(x: rect.minX + rect.width * 0.26, y: rect.minY + rect.height * 0.22, width: rect.width * 0.16, height: 2))
    }

    private func drawMushroom(context: inout GraphicsContext, tile: CGSize, column: CGFloat, row: CGFloat, scale: CGFloat) {
        let x = column * tile.width
        let y = row * tile.height
        let w = tile.width * scale
        let h = tile.height * scale
        drawRect(context: &context, color: Color.pixelInk.opacity(0.18), rect: CGRect(x: x + w * 0.18, y: y + h * 0.82, width: w * 0.7, height: 2))
        drawRect(context: &context, color: Color.pixelCream, rect: CGRect(x: x + w * 0.38, y: y + h * 0.46, width: w * 0.22, height: h * 0.36))
        drawRect(context: &context, color: Color.pixelBerry, rect: CGRect(x: x + w * 0.16, y: y + h * 0.20, width: w * 0.66, height: h * 0.30))
        drawRect(context: &context, color: Color(hex: 0xF7DFA2), rect: CGRect(x: x + w * 0.28, y: y + h * 0.26, width: 3, height: 3))
    }

    private func drawFlower(context: inout GraphicsContext, tile: CGSize, column: CGFloat, row: CGFloat, scale: CGFloat, color: Color) {
        let x = column * tile.width
        let y = row * tile.height
        drawRect(context: &context, color: palette.grassShadow, rect: CGRect(x: x + tile.width * scale * 0.36, y: y + tile.height * scale * 0.48, width: 2, height: tile.height * scale * 0.32))
        drawRect(context: &context, color: color, rect: CGRect(x: x + tile.width * scale * 0.28, y: y + tile.height * scale * 0.34, width: 3, height: 3))
        drawRect(context: &context, color: color, rect: CGRect(x: x + tile.width * scale * 0.44, y: y + tile.height * scale * 0.34, width: 3, height: 3))
        drawRect(context: &context, color: Color.pixelCream, rect: CGRect(x: x + tile.width * scale * 0.38, y: y + tile.height * scale * 0.39, width: 2, height: 2))
    }

    private func drawRock(context: inout GraphicsContext, tile: CGSize, column: CGFloat, row: CGFloat, scale: CGFloat) {
        let rect = CGRect(x: column * tile.width, y: row * tile.height, width: tile.width * 0.9 * scale, height: tile.height * 0.62 * scale)
        drawRect(context: &context, color: Color.pixelInk.opacity(0.16), rect: rect.offsetBy(dx: 1, dy: 3))
        drawRect(context: &context, color: palette.stoneDark, rect: rect)
        drawRect(context: &context, color: palette.stoneLight, rect: CGRect(x: rect.minX + rect.width * 0.16, y: rect.minY + rect.height * 0.16, width: rect.width * 0.44, height: rect.height * 0.24))
    }

    private func drawLog(context: inout GraphicsContext, tile: CGSize, column: CGFloat, row: CGFloat, scale: CGFloat) {
        let rect = CGRect(x: column * tile.width, y: row * tile.height, width: tile.width * 1.8 * scale, height: tile.height * 0.62 * scale)
        drawRect(context: &context, color: Color.pixelInk.opacity(0.16), rect: rect.offsetBy(dx: 2, dy: 4))
        drawRect(context: &context, color: palette.woodDark, rect: rect)
        drawRect(context: &context, color: palette.wood, rect: rect.insetBy(dx: 2, dy: 3))
        drawRect(context: &context, color: Color.pixelInk.opacity(0.24), rect: CGRect(x: rect.minX + rect.width * 0.18, y: rect.midY, width: rect.width * 0.55, height: 2))
    }

    private func drawSignpost(context: inout GraphicsContext, tile: CGSize, column: CGFloat, row: CGFloat) {
        let x = column * tile.width
        let y = row * tile.height
        drawRect(context: &context, color: palette.woodDark, rect: CGRect(x: x + tile.width * 0.46, y: y + tile.height * 0.24, width: 4, height: tile.height * 1.25))
        drawRect(context: &context, color: Color.pixelInk.opacity(0.20), rect: CGRect(x: x + tile.width * 0.18, y: y + tile.height * 1.42, width: tile.width * 0.62, height: 3))
        drawRect(context: &context, color: palette.woodDark, rect: CGRect(x: x + tile.width * 0.12, y: y + tile.height * 0.16, width: tile.width * 1.08, height: tile.height * 0.34))
        drawRect(context: &context, color: palette.wood, rect: CGRect(x: x + tile.width * 0.18, y: y + tile.height * 0.20, width: tile.width * 0.96, height: tile.height * 0.22))
        drawRect(context: &context, color: Color.pixelInk.opacity(0.42), rect: CGRect(x: x + tile.width * 0.36, y: y + tile.height * 0.28, width: tile.width * 0.48, height: 2))
    }

    private func drawLantern(context: inout GraphicsContext, tile: CGSize, column: CGFloat, row: CGFloat) {
        let x = column * tile.width
        let y = row * tile.height
        let glow = 0.32 + sin(phase * 3.2) * 0.12
        drawRect(context: &context, color: palette.firefly.opacity(glow), rect: CGRect(x: x - tile.width * 0.16, y: y + tile.height * 0.26, width: tile.width * 1.18, height: tile.height * 0.92))
        drawRect(context: &context, color: palette.woodDark, rect: CGRect(x: x + tile.width * 0.46, y: y, width: 3, height: tile.height * 1.26))
        drawRect(context: &context, color: Color.pixelInk, rect: CGRect(x: x + tile.width * 0.28, y: y + tile.height * 0.34, width: tile.width * 0.42, height: tile.height * 0.42))
        drawRect(context: &context, color: palette.firefly, rect: CGRect(x: x + tile.width * 0.34, y: y + tile.height * 0.40, width: tile.width * 0.30, height: tile.height * 0.28))
        drawRect(context: &context, color: Color.white.opacity(0.78), rect: CGRect(x: x + tile.width * 0.44, y: y + tile.height * 0.44, width: 2, height: 2))
    }

    private func drawShrine(context: inout GraphicsContext, tile: CGSize, column: CGFloat, row: CGFloat) {
        let x = column * tile.width
        let y = row * tile.height
        drawRect(context: &context, color: Color.pixelInk.opacity(0.16), rect: CGRect(x: x + 3, y: y + tile.height * 1.35, width: tile.width * 1.55, height: 4))
        drawRect(context: &context, color: palette.stoneDark, rect: CGRect(x: x + tile.width * 0.2, y: y + tile.height * 0.62, width: tile.width * 1.25, height: tile.height * 0.84))
        drawRect(context: &context, color: palette.stoneLight, rect: CGRect(x: x + tile.width * 0.32, y: y + tile.height * 0.74, width: tile.width * 1.0, height: tile.height * 0.54))
        drawRect(context: &context, color: palette.magic.opacity(0.75), rect: CGRect(x: x + tile.width * 0.72, y: y + tile.height * 0.88, width: 4, height: 4))
        drawRect(context: &context, color: palette.woodDark, rect: CGRect(x: x + tile.width * 0.05, y: y + tile.height * 0.46, width: tile.width * 1.58, height: tile.height * 0.20))
    }

    private func drawCrystal(context: inout GraphicsContext, tile: CGSize, column: CGFloat, row: CGFloat) {
        let x = column * tile.width
        let y = row * tile.height
        let glow = 0.28 + sin(phase * 2.8) * 0.14
        drawRect(context: &context, color: palette.magic.opacity(glow), rect: CGRect(x: x - tile.width * 0.1, y: y, width: tile.width * 1.1, height: tile.height * 1.15))
        drawRect(context: &context, color: Color.pixelInk.opacity(0.28), rect: CGRect(x: x + tile.width * 0.36, y: y + tile.height * 0.16, width: tile.width * 0.34, height: tile.height * 0.76))
        drawRect(context: &context, color: palette.magic, rect: CGRect(x: x + tile.width * 0.42, y: y + tile.height * 0.08, width: tile.width * 0.25, height: tile.height * 0.78))
        drawRect(context: &context, color: Color.white.opacity(0.7), rect: CGRect(x: x + tile.width * 0.49, y: y + tile.height * 0.18, width: 2, height: tile.height * 0.28))
    }

    private func drawCottage(context: inout GraphicsContext, tile: CGSize, column: CGFloat, row: CGFloat) {
        let x = column * tile.width
        let y = row * tile.height
        drawRect(context: &context, color: Color.pixelInk.opacity(0.18), rect: CGRect(x: x + 2, y: y + tile.height * 1.34, width: tile.width * 3.0, height: 5))
        drawRect(context: &context, color: palette.woodDark, rect: CGRect(x: x + tile.width * 0.35, y: y + tile.height * 0.72, width: tile.width * 2.1, height: tile.height * 0.8))
        drawRect(context: &context, color: palette.wood, rect: CGRect(x: x + tile.width * 0.50, y: y + tile.height * 0.82, width: tile.width * 1.8, height: tile.height * 0.58))
        drawRect(context: &context, color: Color.pixelInk, rect: CGRect(x: x + tile.width * 0.18, y: y + tile.height * 0.42, width: tile.width * 2.45, height: tile.height * 0.36))
        drawRect(context: &context, color: Color(hex: 0x8D5B45), rect: CGRect(x: x + tile.width * 0.26, y: y + tile.height * 0.46, width: tile.width * 2.28, height: tile.height * 0.22))
        drawRect(context: &context, color: palette.firefly.opacity(0.75), rect: CGRect(x: x + tile.width * 1.65, y: y + tile.height * 0.98, width: tile.width * 0.26, height: tile.height * 0.22))
    }

    private func drawTower(context: inout GraphicsContext, tile: CGSize, column: CGFloat, row: CGFloat) {
        let x = column * tile.width
        let y = row * tile.height
        drawRect(context: &context, color: Color.pixelInk.opacity(0.14), rect: CGRect(x: x + tile.width * 0.26, y: y + tile.height * 2.1, width: tile.width * 1.7, height: 4))
        drawRect(context: &context, color: palette.stoneDark.opacity(0.75), rect: CGRect(x: x + tile.width * 0.5, y: y + tile.height * 0.6, width: tile.width * 1.0, height: tile.height * 1.6))
        drawRect(context: &context, color: palette.stoneLight.opacity(0.78), rect: CGRect(x: x + tile.width * 0.62, y: y + tile.height * 0.72, width: tile.width * 0.74, height: tile.height * 1.34))
        drawRect(context: &context, color: Color.pixelInk, rect: CGRect(x: x + tile.width * 0.34, y: y + tile.height * 0.34, width: tile.width * 1.36, height: tile.height * 0.30))
        drawRect(context: &context, color: palette.treeDark, rect: CGRect(x: x + tile.width * 0.46, y: y + tile.height * 0.18, width: tile.width * 1.12, height: tile.height * 0.28))
        drawRect(context: &context, color: palette.magic.opacity(0.65), rect: CGRect(x: x + tile.width * 0.92, y: y + tile.height * 1.12, width: 3, height: 5))
    }

    private func drawRuins(context: inout GraphicsContext, tile: CGSize, column: CGFloat, row: CGFloat) {
        let x = column * tile.width
        let y = row * tile.height
        drawRect(context: &context, color: Color.pixelInk.opacity(0.14), rect: CGRect(x: x, y: y + tile.height * 1.22, width: tile.width * 2.0, height: 4))
        drawRect(context: &context, color: palette.stoneDark.opacity(0.62), rect: CGRect(x: x + tile.width * 0.1, y: y + tile.height * 0.7, width: tile.width * 0.32, height: tile.height * 0.7))
        drawRect(context: &context, color: palette.stoneDark.opacity(0.62), rect: CGRect(x: x + tile.width * 1.3, y: y + tile.height * 0.52, width: tile.width * 0.32, height: tile.height * 0.88))
        drawRect(context: &context, color: palette.stoneLight.opacity(0.55), rect: CGRect(x: x + tile.width * 0.15, y: y + tile.height * 0.46, width: tile.width * 1.5, height: tile.height * 0.22))
    }

    private func drawPixelHill(context: inout GraphicsContext, points: [CGPoint], color: Color) {
        guard let first = points.first, let last = points.last else { return }
        var path = Path()
        path.move(to: CGPoint(x: first.x, y: last.y + 100))
        for point in points {
            path.addLine(to: point)
        }
        path.addLine(to: CGPoint(x: last.x, y: last.y + 100))
        path.closeSubpath()
        context.fill(path, with: .color(color))
    }

    private func tileRect(column: Int, row: Int, tile: CGSize) -> CGRect {
        CGRect(x: CGFloat(column) * tile.width, y: CGFloat(row) * tile.height, width: tile.width, height: tile.height)
    }

    private func tileRect(column: CGFloat, row: CGFloat, tile: CGSize) -> CGRect {
        CGRect(x: column * tile.width, y: row * tile.height, width: tile.width, height: tile.height)
    }

    private func variation(base: Color, column: Int, row: Int, amount: Double) -> Color {
        let value = Double((column * 17 + row * 31) % 5 - 2) * amount
        return base.opacity(min(1, 0.92 + abs(value) * 0.8))
    }

    private func drawRect(context: inout GraphicsContext, color: Color, rect: CGRect) {
        context.fill(Path(rect), with: .color(color))
    }
}

struct TilePalette {
    let skyTop: Color
    let skyMid: Color
    let skyLow: Color
    let treeMist: Color
    let distantHill: Color
    let nearHill: Color
    let grass: Color
    let deepGrass: Color
    let grassLight: Color
    let grassShadow: Color
    let path: Color
    let pathLight: Color
    let pathPebble: Color
    let pathEdge: Color
    let mud: Color
    let water: Color
    let waterDark: Color
    let waterLight: Color
    let waterFoam: Color
    let tree: Color
    let treeDark: Color
    let treeLight: Color
    let bush: Color
    let bushDark: Color
    let trunk: Color
    let trunkDark: Color
    let wood: Color
    let woodDark: Color
    let stoneLight: Color
    let stoneDark: Color
    let flowerPink: Color
    let flowerGold: Color
    let magic: Color
    let firefly: Color

    init(zoneKey: String?, backgroundKey: String?) {
        switch backgroundKey ?? zoneKey {
        case "background-moonlit", "village":
            skyTop = Color(hex: 0x6577AE)
            skyMid = Color(hex: 0x7D91C7)
            skyLow = Color(hex: 0x9AA6CE)
            treeMist = Color(hex: 0x687D9C)
            distantHill = Color(hex: 0x4C5B7C)
            nearHill = Color(hex: 0x526D74)
            grass = Color(hex: 0x5E8C6F)
            deepGrass = Color(hex: 0x3E6C58)
            grassLight = Color(hex: 0x92C38F)
            grassShadow = Color(hex: 0x315641)
            path = Color(hex: 0xA78967)
            pathLight = Color(hex: 0xD3B37B)
            pathPebble = Color(hex: 0x74604E)
            pathEdge = Color(hex: 0x6E5D48)
            mud = Color(hex: 0x695A4B)
            water = Color(hex: 0x5A83A3)
            waterDark = Color(hex: 0x355D78)
            waterLight = Color(hex: 0x91B8CC)
            waterFoam = Color(hex: 0xBDDCEC)
            tree = Color(hex: 0x4F8066)
            treeDark = Color(hex: 0x243D42)
            treeLight = Color(hex: 0x76A785)
            bush = Color(hex: 0x6FA36D)
            bushDark = Color(hex: 0x365C46)
            trunk = Color(hex: 0x795A43)
            trunkDark = Color(hex: 0x473426)
            wood = Color(hex: 0xA87B4E)
            woodDark = Color(hex: 0x5B3D2D)
            stoneLight = Color(hex: 0xB5B9A9)
            stoneDark = Color(hex: 0x677276)
            flowerPink = Color(hex: 0xE7A0C5)
            flowerGold = Color(hex: 0xE6C76B)
            magic = Color(hex: 0xBFA7FF)
            firefly = Color(hex: 0xFFE98A)
        default:
            skyTop = Color(hex: 0x86BBD1)
            skyMid = Color(hex: 0x9CC8D5)
            skyLow = Color(hex: 0xBDD9C7)
            treeMist = Color(hex: 0x8FB98A)
            distantHill = Color(hex: 0x6A9C76)
            nearHill = Color(hex: 0x5C8C66)
            grass = Color(hex: 0x75A85F)
            deepGrass = Color(hex: 0x4E814E)
            grassLight = Color(hex: 0xA0C97B)
            grassShadow = Color(hex: 0x3B6B3C)
            path = Color(hex: 0xB98858)
            pathLight = Color(hex: 0xE0BC7A)
            pathPebble = Color(hex: 0x806447)
            pathEdge = Color(hex: 0x75523A)
            mud = Color(hex: 0x725944)
            water = Color(hex: 0x5FA8B6)
            waterDark = Color(hex: 0x347A8B)
            waterLight = Color(hex: 0x9BD5D8)
            waterFoam = Color(hex: 0xD2F1EA)
            tree = Color(hex: 0x538A4D)
            treeDark = Color(hex: 0x27543D)
            treeLight = Color(hex: 0x87B85E)
            bush = Color(hex: 0x6FAF5E)
            bushDark = Color(hex: 0x3E7042)
            trunk = Color(hex: 0x7E573A)
            trunkDark = Color(hex: 0x4E3325)
            wood = Color(hex: 0xA87547)
            woodDark = Color(hex: 0x5C3A29)
            stoneLight = Color(hex: 0xB8BDA8)
            stoneDark = Color(hex: 0x687267)
            flowerPink = Color(hex: 0xE895B8)
            flowerGold = Color(hex: 0xE7C85C)
            magic = Color(hex: 0x9BDCD1)
            firefly = Color(hex: 0xF6E889)
        }
    }
}

enum TileKind {
    case grass
    case deepGrass
    case path
    case pathEdge
    case water
    case waterBank
    case stone
}

struct TileModel: Identifiable {
    let id: String
    let column: Int
    let row: Int
    let kind: TileKind
}

enum FantasyPropKind {
    case tree
    case bush
    case mushroom
    case flower
    case rock
    case log
    case sign
    case lantern
    case shrine
    case crystal
}

struct FantasyProp {
    let kind: FantasyPropKind
    let column: CGFloat
    let row: CGFloat
    let scale: CGFloat
    let color: Color?

    init(_ kind: FantasyPropKind, column: CGFloat, row: CGFloat, scale: CGFloat = 1, color: Color? = nil) {
        self.kind = kind
        self.column = column
        self.row = row
        self.scale = scale
        self.color = color
    }
}

enum ForestPathTileSet {
    static let steppingStones: [(x: Int, y: Int)] = [
        (4, 14), (5, 14), (4, 16), (5, 17), (6, 17), (7, 18)
    ]

    static let backObjects: [FantasyProp] = [
        FantasyProp(.tree, column: -0.4, row: 6.4, scale: 1.05),
        FantasyProp(.tree, column: 2.0, row: 7.0, scale: 0.85),
        FantasyProp(.tree, column: 16.6, row: 6.7, scale: 1.08),
        FantasyProp(.tree, column: 18.0, row: 8.2, scale: 0.88),
        FantasyProp(.bush, column: 7.9, row: 9.2, scale: 1.1),
        FantasyProp(.bush, column: 12.7, row: 8.8, scale: 0.9)
    ]

    static let props: [FantasyProp] = [
        FantasyProp(.sign, column: 12.3, row: 12.0),
        FantasyProp(.lantern, column: 15.6, row: 14.1),
        FantasyProp(.shrine, column: 13.5, row: 17.3),
        FantasyProp(.crystal, column: 13.0, row: 17.0),
        FantasyProp(.log, column: 8.4, row: 19.2, scale: 0.82),
        FantasyProp(.rock, column: 2.0, row: 20.7, scale: 0.9),
        FantasyProp(.rock, column: 17.0, row: 18.2, scale: 1.0),
        FantasyProp(.mushroom, column: 1.2, row: 16.2, scale: 0.9),
        FantasyProp(.mushroom, column: 16.2, row: 20.4, scale: 0.8),
        FantasyProp(.flower, column: 10.2, row: 11.5, scale: 0.8, color: Color(hex: 0xE895B8)),
        FantasyProp(.flower, column: 17.5, row: 15.5, scale: 0.78, color: Color(hex: 0xE7C85C)),
        FantasyProp(.bush, column: 0.2, row: 18.7, scale: 1.0),
        FantasyProp(.bush, column: 18.2, row: 13.2, scale: 0.95)
    ]

    static let foregroundObjects: [FantasyProp] = [
        FantasyProp(.tree, column: -1.0, row: 20.1, scale: 1.10),
        FantasyProp(.tree, column: 18.1, row: 20.4, scale: 1.02),
        FantasyProp(.bush, column: 3.6, row: 25.0, scale: 1.12),
        FantasyProp(.bush, column: 15.2, row: 24.4, scale: 1.05),
        FantasyProp(.flower, column: 7.1, row: 24.8, scale: 0.9, color: Color(hex: 0xE895B8)),
        FantasyProp(.flower, column: 13.3, row: 25.2, scale: 0.85, color: Color(hex: 0xE7C85C)),
        FantasyProp(.rock, column: 11.8, row: 24.0, scale: 0.9)
    ]

    static func tileKind(column: Int, row: Int) -> TileKind {
        if isWater(column: column, row: row) {
            return .water
        }

        if isWaterBank(column: column, row: row) {
            return .waterBank
        }

        if isPath(column: column, row: row) {
            return .path
        }

        if isPathEdge(column: column, row: row) {
            return .pathEdge
        }

        if (column + row * 3).isMultiple(of: 11) {
            return .deepGrass
        }

        return .grass
    }

    static func isWater(column: Int, row: Int) -> Bool {
        let center = row < 15 ? 4 : row < 18 ? 5 : 3
        return row >= 12 && row <= 20 && column >= center - 2 && column <= center + 1
    }

    private static func isWaterBank(column: Int, row: Int) -> Bool {
        row >= 11 && row <= 21 && !isWater(column: column, row: row) && (isWater(column: column - 1, row: row) || isWater(column: column + 1, row: row) || isWater(column: column, row: row - 1) || isWater(column: column, row: row + 1))
    }

    private static func isPath(column: Int, row: Int) -> Bool {
        let center: Int
        switch row {
        case 7...10: center = 12
        case 11...14: center = 13
        case 15...18: center = 12
        case 19...23: center = 11
        default: center = 10
        }
        let width = row > 20 ? 3 : 2
        return row >= 9 && column >= center - width && column <= center + width
    }

    private static func isPathEdge(column: Int, row: Int) -> Bool {
        guard row >= 9 else { return false }
        return isPath(column: column - 1, row: row) || isPath(column: column + 1, row: row) || isPath(column: column, row: row - 1) || isPath(column: column, row: row + 1)
    }
}
