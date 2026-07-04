import SwiftUI

struct QuestCompleteView: View {
    let reward: QuestReward
    let characterClass: CharacterClassModel
    let bodyStyle: CharacterBodyStyle
    let equippedItems: [ShopItemModel]
    let onContinue: () -> Void

    var body: some View {
        ZStack {
            Color(hex: 0x6E9A77).ignoresSafeArea()
            ForestTilePattern()
                .opacity(0.24)
                .ignoresSafeArea()

            VStack(spacing: 18) {
                Spacer(minLength: 16)

                PixelPanel(fill: Color.pixelCream) {
                    VStack(spacing: 16) {
                        Text("QUEST COMPLETE!")
                            .font(.system(size: 24, weight: .black, design: .rounded))
                            .foregroundStyle(Color.pixelInk)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .minimumScaleFactor(0.78)

                        PixelCharacterView(
                            characterClass: characterClass,
                            bodyStyle: bodyStyle,
                            equippedItems: equippedItems,
                            isWalking: true,
                            isReacting: false,
                            size: 164
                        )

                        Text(reward.questName)
                            .font(.system(size: 16, weight: .black, design: .rounded))
                            .foregroundStyle(Color.pixelInk)
                    }
                    .frame(maxWidth: .infinity)
                }

                PixelPanel {
                    VStack(spacing: 12) {
                        rewardRow(icon: "bitcoinsign.circle.fill", title: "Coins earned", value: "+\(reward.coins)")
                        rewardRow(icon: "sparkles", title: "Focus XP", value: "+\(reward.xp)")
                        rewardRow(icon: "map.fill", title: "Zone progress", value: "+\(reward.zoneProgress)%")
                        rewardRow(icon: "shippingbox.fill", title: "Item found", value: reward.itemFoundName ?? "None")
                    }
                }

                Button {
                    onContinue()
                } label: {
                    HStack {
                        Image(systemName: "checkmark")
                        Text("Collect Rewards")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PixelButtonStyle(fill: Color.pixelGold))

                Spacer(minLength: 16)
            }
            .padding(18)
        }
    }

    private func rewardRow(icon: String, title: String, value: String) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .black))
                .frame(width: 24)
            Text(title)
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(Color.pixelInk.opacity(0.68))
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundStyle(Color.pixelInk)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
    }
}
