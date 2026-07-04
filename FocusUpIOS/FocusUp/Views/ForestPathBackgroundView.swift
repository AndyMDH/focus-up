import SwiftUI

struct ForestPathBackgroundView: View {
    let zone: ZoneModel?
    let isQuestActive: Bool
    let equippedBackground: ShopItemModel?

    var body: some View {
        TimelineView(.animation) { timeline in
            GeometryReader { proxy in
                let size = proxy.size
                let phase = timeline.date.timeIntervalSinceReferenceDate
                let palette = ScenePalette(zoneKey: zone?.paletteKey, backgroundKey: equippedBackground?.visualKey)

                ZStack {
                    palette.sky

                    VStack(spacing: 0) {
                        palette.sky
                            .frame(height: size.height * 0.18)
                        palette.distant
                            .frame(height: size.height * 0.18)
                        palette.ground
                    }

                    PixelHills(color: palette.distantShadow)
                        .frame(height: size.height * 0.22)
                        .offset(y: -size.height * 0.15)

                    TreeLine(color: palette.treeDark, highlight: palette.treeLight, phase: phase, size: size)
                        .frame(maxHeight: .infinity, alignment: .top)
                        .padding(.top, size.height * 0.12)

                    PixelPath(color: palette.path, edge: palette.pathEdge, active: isQuestActive, phase: phase)
                        .frame(width: size.width, height: size.height)

                    if isQuestActive {
                        PathSparkles(phase: phase)
                            .padding(.top, size.height * 0.22)
                    }
                }
                .clipped()
            }
        }
    }
}

private struct ScenePalette {
    let sky: Color
    let distant: Color
    let distantShadow: Color
    let ground: Color
    let treeDark: Color
    let treeLight: Color
    let path: Color
    let pathEdge: Color

    init(zoneKey: String?, backgroundKey: String?) {
        switch backgroundKey ?? zoneKey {
        case "background-moonlit", "village":
            sky = Color(hex: 0x7387B8)
            distant = Color(hex: 0x566E9D)
            distantShadow = Color(hex: 0x3F527B)
            ground = Color(hex: 0x557C69)
            treeDark = Color(hex: 0x273B46)
            treeLight = Color(hex: 0x5D8A78)
            path = Color(hex: 0xA88968)
            pathEdge = Color(hex: 0x6A5747)
        case "background-rain", "cave":
            sky = Color(hex: 0x8FA6AD)
            distant = Color(hex: 0x6F8B91)
            distantShadow = Color(hex: 0x536C74)
            ground = Color(hex: 0x4F7163)
            treeDark = Color(hex: 0x2F4B4E)
            treeLight = Color(hex: 0x70937B)
            path = Color(hex: 0x9F8D73)
            pathEdge = Color(hex: 0x62594B)
        case "library":
            sky = Color(hex: 0xB78B6D)
            distant = Color(hex: 0x8D6858)
            distantShadow = Color(hex: 0x654C49)
            ground = Color(hex: 0x6E855C)
            treeDark = Color(hex: 0x46503B)
            treeLight = Color(hex: 0x8CA764)
            path = Color(hex: 0xC4A06A)
            pathEdge = Color(hex: 0x7A5A42)
        case "garden":
            sky = Color(hex: 0x93C6D4)
            distant = Color(hex: 0xA7C480)
            distantShadow = Color(hex: 0x729B79)
            ground = Color(hex: 0x6FAE7C)
            treeDark = Color(hex: 0x3E7059)
            treeLight = Color(hex: 0xA0C978)
            path = Color(hex: 0xD0B270)
            pathEdge = Color(hex: 0x89744B)
        default:
            sky = Color(hex: 0x9BC7D9)
            distant = Color(hex: 0x8DBB83)
            distantShadow = Color(hex: 0x5D8D6C)
            ground = Color(hex: 0x6FA45E)
            treeDark = Color(hex: 0x315E42)
            treeLight = Color(hex: 0x83B35F)
            path = Color(hex: 0xC19662)
            pathEdge = Color(hex: 0x76513A)
        }
    }
}

private struct PixelHills: View {
    let color: Color

    var body: some View {
        GeometryReader { proxy in
            Path { path in
                let width = proxy.size.width
                let height = proxy.size.height
                path.move(to: CGPoint(x: 0, y: height))
                path.addLine(to: CGPoint(x: 0, y: height * 0.58))
                path.addLine(to: CGPoint(x: width * 0.18, y: height * 0.36))
                path.addLine(to: CGPoint(x: width * 0.38, y: height * 0.62))
                path.addLine(to: CGPoint(x: width * 0.58, y: height * 0.28))
                path.addLine(to: CGPoint(x: width * 0.78, y: height * 0.58))
                path.addLine(to: CGPoint(x: width, y: height * 0.38))
                path.addLine(to: CGPoint(x: width, y: height))
                path.closeSubpath()
            }
            .fill(color)
        }
    }
}

private struct TreeLine: View {
    let color: Color
    let highlight: Color
    let phase: TimeInterval
    let size: CGSize

    var body: some View {
        let columns = max(Int(size.width / 46), 7)

        HStack(alignment: .top, spacing: 8) {
            ForEach(0..<columns, id: \.self) { index in
                PixelTree(
                    trunk: Color(hex: 0x6F4B35),
                    leaves: index.isMultiple(of: 2) ? color : highlight,
                    height: CGFloat(86 + (index % 3) * 22)
                )
                .offset(y: CGFloat((index % 2) * 22) + CGFloat(sin(phase + Double(index)) * 1.5))
            }
        }
        .frame(width: size.width + 32)
    }
}

private struct PixelTree: View {
    let trunk: Color
    let leaves: Color
    let height: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(leaves)
                .frame(width: 34, height: height * 0.26)
            HStack(spacing: 0) {
                Rectangle().fill(leaves).frame(width: 12, height: height * 0.18)
                Rectangle().fill(leaves.opacity(0.88)).frame(width: 30, height: height * 0.18)
                Rectangle().fill(leaves).frame(width: 12, height: height * 0.18)
            }
            Rectangle()
                .fill(leaves.opacity(0.94))
                .frame(width: 46, height: height * 0.24)
            Rectangle()
                .fill(trunk)
                .frame(width: 12, height: height * 0.32)
        }
        .overlay(alignment: .topLeading) {
            Rectangle()
                .fill(Color.white.opacity(0.14))
                .frame(width: 8, height: height * 0.32)
                .offset(x: 8, y: 6)
        }
    }
}

private struct PixelPath: View {
    let color: Color
    let edge: Color
    let active: Bool
    let phase: TimeInterval

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let height = proxy.size.height
            let speed = active ? phase * 34 : phase * 8
            let loop = CGFloat(speed).truncatingRemainder(dividingBy: 56)

            ZStack(alignment: .bottom) {
                Rectangle()
                    .fill(edge)
                    .frame(height: height * 0.27)
                    .position(x: width / 2, y: height * 0.85)

                Rectangle()
                    .fill(color)
                    .frame(height: height * 0.22)
                    .position(x: width / 2, y: height * 0.86)

                Rectangle()
                    .fill(Color(hex: 0x7EAA5C))
                    .frame(height: 18)
                    .position(x: width / 2, y: height * 0.69)

                Rectangle()
                    .fill(Color(hex: 0x4E7A42))
                    .frame(height: 7)
                    .position(x: width / 2, y: height * 0.705)

                ForEach(0..<24, id: \.self) { index in
                    let x = CGFloat(index) * 56 - loop - 30
                    let y = height * (0.74 + CGFloat(index % 4) * 0.035)

                    Rectangle()
                        .fill(index.isMultiple(of: 3) ? Color(hex: 0xF0D19A).opacity(0.68) : Color(hex: 0x8C6849).opacity(0.52))
                        .frame(width: CGFloat(12 + (index % 3) * 6), height: CGFloat(5 + index % 2))
                        .position(x: x, y: y)
                }

                ForEach(0..<18, id: \.self) { index in
                    let x = CGFloat(index) * 64 - loop * 0.65 - 22
                    Rectangle()
                        .fill(index.isMultiple(of: 2) ? Color(hex: 0x5F914A) : Color(hex: 0xDDB765))
                        .frame(width: 5, height: CGFloat(10 + (index % 3) * 4))
                        .position(x: x, y: height * 0.665)
                }
            }
        }
    }
}

private struct PathSparkles: View {
    let phase: TimeInterval

    var body: some View {
        GeometryReader { proxy in
            ForEach(0..<9, id: \.self) { index in
                let cycle = (phase * 0.8 + Double(index) * 0.31).truncatingRemainder(dividingBy: 1)
                let x = proxy.size.width * (0.22 + CGFloat(index % 4) * 0.16)
                let y = proxy.size.height * CGFloat(0.18 + cycle * 0.7)

                Rectangle()
                    .fill(index.isMultiple(of: 2) ? Color.pixelGold : Color.pixelCream)
                    .frame(width: 4 + CGFloat(index % 2) * 3, height: 4 + CGFloat(index % 2) * 3)
                    .opacity(0.25 + cycle * 0.65)
                    .position(x: x, y: y)
            }
        }
    }
}
