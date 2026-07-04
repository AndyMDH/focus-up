import SwiftData
import SwiftUI

struct InventoryView: View {
    @Query(sort: \ShopItemModel.name) private var items: [ShopItemModel]

    private var ownedItems: [ShopItemModel] {
        items.filter(\.isOwned)
    }

    var body: some View {
        PixelSheetChrome(title: "Inventory") {
            ScrollView {
                LazyVStack(spacing: 12) {
                    if ownedItems.isEmpty {
                        PixelPanel {
                            PixelHeaderText("Empty pack", subtitle: "No gear yet.")
                        }
                    } else {
                        ForEach(ShopCategory.allCases) { category in
                            let categoryItems = ownedItems.filter { $0.category == category }
                            if !categoryItems.isEmpty {
                                inventorySection(category: category, items: categoryItems)
                            }
                        }
                    }
                }
                .padding(16)
                .padding(.bottom, 28)
            }
        }
    }

    private func inventorySection(category: ShopCategory, items: [ShopItemModel]) -> some View {
        PixelPanel {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: category.iconName)
                    PixelHeaderText(category.title)
                    Spacer()
                }

                ForEach(items) { item in
                    HStack(spacing: 10) {
                        Rectangle()
                            .fill(item.isEquipped ? Color.pixelGold : Color.pixelMint)
                            .frame(width: 12, height: 12)
                            .overlay(Rectangle().stroke(Color.pixelInk, lineWidth: 2))
                        Text(item.name)
                            .font(.system(size: 13, weight: .black, design: .rounded))
                            .foregroundStyle(Color.pixelInk)
                            .lineLimit(1)
                            .minimumScaleFactor(0.72)
                        Spacer()
                        if item.isEquipped {
                            PixelTag(text: "Equipped", fill: Color.pixelGold)
                        }
                    }
                }
            }
        }
    }
}
