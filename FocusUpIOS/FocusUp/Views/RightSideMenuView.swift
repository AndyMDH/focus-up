import SwiftUI

enum GameMenu: String, CaseIterable, Identifiable {
    case quests
    case shop
    case character
    case inventory
    case zones
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .quests: "Quests"
        case .shop: "Shop"
        case .character: "Character"
        case .inventory: "Inventory"
        case .zones: "Zones"
        case .settings: "Settings"
        }
    }

    var iconName: String {
        switch self {
        case .quests: "book.closed.fill"
        case .shop: "bag.fill"
        case .character: "person.crop.square.fill"
        case .inventory: "shippingbox.fill"
        case .zones: "map.fill"
        case .settings: "gearshape.fill"
        }
    }
}

struct RightSideMenuView: View {
    @Binding var selectedMenu: GameMenu?

    var body: some View {
        VStack(spacing: 9) {
            ForEach(GameMenu.allCases) { menu in
                Button {
                    selectedMenu = menu
                } label: {
                    Image(systemName: menu.iconName)
                }
                .buttonStyle(PixelIconButtonStyle(fill: Color.pixelCream, isActive: selectedMenu == menu))
                .accessibilityLabel(menu.title)
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 7)
        .background(
            PixelFrameBackground(
                fill: Color(hex: 0x5D432E).opacity(0.72),
                border: Color.pixelInk,
                shadow: Color.pixelShadow.opacity(0.42),
                shadowOffset: 3,
                lineWidth: 2,
                highlightOpacity: 0.08
            )
        )
    }
}
