import SwiftData
import SwiftUI

struct ShopView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ShopItemModel.name) private var items: [ShopItemModel]
    let progress: PlayerProgressModel
    @State private var selectedCategory: ShopCategory = .cloaks

    private var filteredItems: [ShopItemModel] {
        items
            .filter { $0.category == selectedCategory }
            .sorted { lhs, rhs in
                if lhs.isOwned != rhs.isOwned { return lhs.isOwned && !rhs.isOwned }
                return lhs.price < rhs.price
            }
    }

    var body: some View {
        PixelSheetChrome(title: "Shop") {
            VStack(spacing: 12) {
                HStack {
                    PixelStatPill(iconName: "bitcoinsign.circle.fill", title: "Coins", value: "\(progress.coins)", fill: Color.pixelGold)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)

                categoryStrip

                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredItems) { item in
                            itemRow(item)
                        }
                    }
                    .padding(16)
                    .padding(.bottom, 28)
                }
            }
        }
    }

    private var categoryStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(ShopCategory.allCases) { category in
                    Button {
                        selectedCategory = category
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: category.iconName)
                            Text(category.title)
                        }
                    }
                    .buttonStyle(
                        PixelButtonStyle(
                            fill: selectedCategory == category ? Color.pixelGold : Color.pixelCream,
                            foreground: Color.pixelInk
                        )
                    )
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private func itemRow(_ item: ShopItemModel) -> some View {
        PixelPanel(fill: item.isEquipped ? Color(hex: 0xF8D986) : Color.pixelParchment) {
            HStack(spacing: 12) {
                itemPreview(item)

                VStack(alignment: .leading, spacing: 5) {
                    Text(item.name)
                        .font(.system(size: 15, weight: .black, design: .rounded))
                        .foregroundStyle(Color.pixelInk)
                        .lineLimit(2)
                        .minimumScaleFactor(0.78)

                    Text(item.detail)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.pixelInk.opacity(0.7))
                        .lineLimit(2)

                    HStack {
                        PixelTag(text: item.isOwned ? "Owned" : "\(item.price) coins", fill: item.isOwned ? Color.pixelMint : Color.pixelCream)
                        if item.isEquipped {
                            PixelTag(text: "Equipped", fill: Color.pixelGold)
                        }
                    }
                }

                Spacer(minLength: 8)

                Button {
                    buyOrEquip(item)
                } label: {
                    Text(actionTitle(for: item))
                }
                .buttonStyle(PixelButtonStyle(fill: actionFill(for: item)))
                .disabled(!item.isOwned && progress.coins < item.price)
                .frame(width: 96)
            }
        }
    }

    private func itemPreview(_ item: ShopItemModel) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5)
                .fill(Color(hex: 0xD99C65))
                .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.pixelInk, lineWidth: 3))

            Image(systemName: item.category.iconName)
                .font(.system(size: 22, weight: .black))
                .foregroundStyle(Color.pixelInk)

            Rectangle()
                .fill(item.isOwned ? Color.pixelMint : Color.pixelInk.opacity(0.18))
                .frame(width: 12, height: 12)
                .offset(x: 22, y: -22)
        }
        .frame(width: 58, height: 58)
    }

    private func actionTitle(for item: ShopItemModel) -> String {
        if item.isEquipped { return "Equipped" }
        if item.isOwned { return "Equip" }
        if progress.coins < item.price { return "Need \(item.price)" }
        return "Buy"
    }

    private func actionFill(for item: ShopItemModel) -> Color {
        if item.isEquipped { return Color.pixelMint }
        if item.isOwned { return Color.pixelGold }
        if progress.coins < item.price { return Color(hex: 0xB68E7C) }
        return Color.pixelGold
    }

    private func buyOrEquip(_ item: ShopItemModel) {
        if !item.isOwned {
            guard progress.coins >= item.price else { return }
            progress.coins -= item.price
            item.isOwned = true
        }

        for ownedItem in items where ownedItem.category == item.category {
            ownedItem.isEquipped = false
        }
        item.isEquipped = true
        progress.lastUpdatedAt = .now

        try? modelContext.save()
    }
}
