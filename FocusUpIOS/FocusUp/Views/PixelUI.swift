import SwiftUI

extension Color {
    init(hex: UInt, opacity: Double = 1) {
        let red = Double((hex >> 16) & 0xff) / 255
        let green = Double((hex >> 8) & 0xff) / 255
        let blue = Double(hex & 0xff) / 255
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: opacity)
    }

    static let pixelInk = Color(hex: 0x2E2733)
    static let pixelShadow = Color(hex: 0x17151D)
    static let pixelCream = Color(hex: 0xFFE8A8)
    static let pixelParchment = Color(hex: 0xF7DFA2)
    static let pixelPanel = Color(hex: 0xF0BE79)
    static let pixelLeaf = Color(hex: 0x5B8E58)
    static let pixelSky = Color(hex: 0x9BC7D9)
    static let pixelBerry = Color(hex: 0xB95D76)
    static let pixelGold = Color(hex: 0xE7B84F)
    static let pixelMint = Color(hex: 0x9AD4B0)
}

struct PixelPanel<Content: View>: View {
    let fill: Color
    let border: Color
    let shadow: Color
    let content: Content

    init(
        fill: Color = Color.pixelParchment,
        border: Color = Color.pixelInk,
        shadow: Color = Color.pixelShadow,
        @ViewBuilder content: () -> Content
    ) {
        self.fill = fill
        self.border = border
        self.shadow = shadow
        self.content = content()
    }

    var body: some View {
        content
            .padding(12)
            .background(
                ZStack(alignment: .bottomTrailing) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(shadow)
                        .offset(x: 4, y: 4)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(fill)
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(border, lineWidth: 3)
                    RoundedRectangle(cornerRadius: 3)
                        .stroke(Color.white.opacity(0.25), lineWidth: 1)
                        .padding(4)
                }
            )
    }
}

struct PixelButtonStyle: ButtonStyle {
    var fill: Color = Color.pixelGold
    var foreground: Color = Color.pixelInk

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .black, design: .rounded))
            .foregroundStyle(foreground)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.76)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(minHeight: 44)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(Color.pixelShadow)
                        .offset(x: 3, y: 3)
                    RoundedRectangle(cornerRadius: 5)
                        .fill(configuration.isPressed ? fill.opacity(0.72) : fill)
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(Color.pixelInk, lineWidth: 3)
                    Rectangle()
                        .fill(Color.white.opacity(configuration.isPressed ? 0.04 : 0.16))
                        .frame(height: 5)
                        .padding(.horizontal, 6)
                        .frame(maxHeight: .infinity, alignment: .top)
                        .padding(.top, 5)
                }
            )
            .offset(y: configuration.isPressed ? 2 : 0)
    }
}

struct PixelIconButtonStyle: ButtonStyle {
    var fill: Color = Color.pixelCream
    var isActive: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 18, weight: .heavy))
            .foregroundStyle(Color.pixelInk)
            .frame(width: 46, height: 46)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.pixelShadow)
                        .offset(x: 3, y: 3)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(isActive ? Color.pixelGold : fill)
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color.pixelInk, lineWidth: 3)
                }
            )
            .offset(y: configuration.isPressed ? 2 : 0)
    }
}

struct PixelProgressBar: View {
    var value: Double
    var fill: Color = Color.pixelMint
    var background: Color = Color(hex: 0x5A4A3B)
    var height: CGFloat = 18

    var body: some View {
        GeometryReader { proxy in
            let clamped = min(max(value, 0), 1)

            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(background)
                RoundedRectangle(cornerRadius: 3)
                    .fill(fill)
                    .frame(width: max(0, proxy.size.width * clamped))
                HStack(spacing: 5) {
                    ForEach(0..<12, id: \.self) { index in
                        Rectangle()
                            .fill(Color.white.opacity(index.isMultiple(of: 2) ? 0.18 : 0.07))
                            .frame(width: 4)
                    }
                }
                .padding(.leading, 6)
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.pixelInk, lineWidth: 3)
            }
        }
        .frame(height: height)
    }
}

struct PixelStatPill: View {
    let iconName: String
    let title: String
    let value: String
    var fill: Color = Color.pixelCream

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: iconName)
                .font(.system(size: 13, weight: .black))
                .frame(width: 18, height: 18)
            VStack(alignment: .leading, spacing: 0) {
                Text(title.uppercased())
                    .font(.system(size: 8, weight: .black, design: .rounded))
                    .foregroundStyle(Color.pixelInk.opacity(0.68))
                    .lineLimit(1)
                Text(value)
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .foregroundStyle(Color.pixelInk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(fill)
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.pixelInk, lineWidth: 2))
        )
    }
}

struct PixelHeaderText: View {
    let title: String
    let subtitle: String?

    init(_ title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title.uppercased())
                .font(.system(size: 18, weight: .black, design: .rounded))
                .foregroundStyle(Color.pixelInk)
                .lineLimit(2)
                .minimumScaleFactor(0.78)

            if let subtitle {
                Text(subtitle)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.pixelInk.opacity(0.72))
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)
            }
        }
    }
}

struct PixelTag: View {
    let text: String
    var fill: Color = Color.pixelMint

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 9, weight: .black, design: .rounded))
            .foregroundStyle(Color.pixelInk)
            .lineLimit(1)
            .minimumScaleFactor(0.72)
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(fill)
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.pixelInk, lineWidth: 2))
            )
    }
}

struct PixelSheetChrome<Content: View>: View {
    let title: String
    let allowsDismiss: Bool
    @Environment(\.dismiss) private var dismiss
    let content: Content

    init(title: String, allowsDismiss: Bool = true, @ViewBuilder content: () -> Content) {
        self.title = title
        self.allowsDismiss = allowsDismiss
        self.content = content()
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x6E9A77).ignoresSafeArea()
                ForestTilePattern()
                    .opacity(0.24)
                    .ignoresSafeArea()

                content
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if allowsDismiss {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 13, weight: .black))
                        }
                        .buttonStyle(PixelIconButtonStyle(fill: Color.pixelParchment))
                    }
                }
            }
        }
    }
}

struct ForestTilePattern: View {
    var body: some View {
        GeometryReader { proxy in
            let columns = Int(proxy.size.width / 28) + 2
            let rows = Int(proxy.size.height / 28) + 2

            VStack(spacing: 0) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: 0) {
                        ForEach(0..<columns, id: \.self) { column in
                            Rectangle()
                                .fill((row + column).isMultiple(of: 2) ? Color(hex: 0x446F55) : Color(hex: 0x7EAA6F))
                                .frame(width: 28, height: 28)
                        }
                    }
                }
            }
        }
    }
}
