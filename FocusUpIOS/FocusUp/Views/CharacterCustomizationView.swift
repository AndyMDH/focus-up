import SwiftData
import SwiftUI

struct CharacterCustomizationView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \ShopItemModel.name) private var items: [ShopItemModel]
    let progress: PlayerProgressModel
    var starterMode: Bool = false

    private var selectedClass: CharacterClassModel {
        progress.selectedCharacterClass ?? .mage
    }

    private var equippedItems: [ShopItemModel] {
        items.filter(\.isEquipped)
    }

    var body: some View {
        PixelSheetChrome(title: starterMode ? "Choose Class" : "Character", allowsDismiss: !starterMode) {
            ScrollView {
                VStack(spacing: 16) {
                    PixelPanel(fill: Color.pixelCream) {
                        VStack(spacing: 12) {
                            PixelCharacterView(
                                characterClass: selectedClass,
                                equippedItems: equippedItems,
                                isWalking: true,
                                isReacting: false,
                                size: 170
                            )

                            PixelHeaderText(selectedClass.title, subtitle: selectedClass.subtitle)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(CharacterClassModel.allCases) { characterClass in
                            Button {
                                progress.selectedCharacterClass = characterClass
                                progress.lastUpdatedAt = .now
                                try? modelContext.save()
                                if starterMode {
                                    dismiss()
                                }
                            } label: {
                                VStack(spacing: 8) {
                                    Image(systemName: characterClass.iconName)
                                        .font(.system(size: 24, weight: .black))
                                    Text(characterClass.title)
                                        .font(.system(size: 14, weight: .black, design: .rounded))
                                    Text(characterClass.weaponName)
                                        .font(.system(size: 10, weight: .bold, design: .rounded))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.75)
                                }
                                .frame(maxWidth: .infinity, minHeight: 104)
                            }
                            .buttonStyle(
                                PixelButtonStyle(
                                    fill: progress.selectedCharacterClass == characterClass ? Color.pixelGold : Color.pixelParchment
                                )
                            )
                        }
                    }

                    PixelPanel {
                        VStack(alignment: .leading, spacing: 10) {
                            PixelHeaderText("Equipped")
                            ForEach(equippedItems.sorted { $0.categoryRaw < $1.categoryRaw }) { item in
                                HStack {
                                    Image(systemName: item.category.iconName)
                                        .frame(width: 24)
                                    Text(item.category.title)
                                        .font(.system(size: 11, weight: .black, design: .rounded))
                                        .foregroundStyle(Color.pixelInk.opacity(0.68))
                                    Spacer()
                                    Text(item.name)
                                        .font(.system(size: 12, weight: .black, design: .rounded))
                                        .foregroundStyle(Color.pixelInk)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.72)
                                }
                            }
                        }
                    }
                }
                .padding(16)
                .padding(.bottom, 28)
            }
        }
        .interactiveDismissDisabled(starterMode && progress.selectedCharacterClass == nil)
    }
}
