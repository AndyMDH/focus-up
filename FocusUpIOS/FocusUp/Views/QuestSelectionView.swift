import SwiftUI

struct QuestSelectionView: View {
    @ObservedObject var questViewModel: QuestViewModel
    let onStart: () -> Void

    var body: some View {
        PixelSheetChrome(title: "Quests") {
            ScrollView {
                VStack(spacing: 14) {
                    ForEach(GameContent.quests) { quest in
                        questCard(quest)
                    }
                }
                .padding(16)
                .padding(.bottom, 28)
            }
        }
    }

    private func questCard(_ quest: QuestModel) -> some View {
        PixelPanel(fill: questViewModel.selectedQuest == quest ? Color.pixelCream : Color.pixelParchment) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    PixelHeaderText(quest.name, subtitle: quest.flavorText)

                    Spacer(minLength: 10)

                    VStack(alignment: .trailing, spacing: 5) {
                        PixelTag(text: "\(quest.durationMinutes)m", fill: Color.pixelMint)
                        PixelTag(text: "+\(quest.zoneProgress)% zone", fill: Color.pixelGold)
                    }
                }

                HStack(spacing: 8) {
                    PixelStatPill(iconName: "bitcoinsign.circle.fill", title: "Coins", value: "+\(quest.rewardCoins)", fill: Color.pixelCream)
                    PixelStatPill(iconName: "sparkles", title: "XP", value: "+\(quest.rewardXP)", fill: Color.pixelCream)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("DISTRACTIONS")
                        .font(.system(size: 9, weight: .black, design: .rounded))
                        .foregroundStyle(Color.pixelInk.opacity(0.62))

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 7) {
                        ForEach(quest.possibleEnemies) { enemy in
                            Text(enemy.rawValue)
                                .font(.system(size: 10, weight: .black, design: .rounded))
                                .lineLimit(1)
                                .minimumScaleFactor(0.65)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 5)
                                .background(
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(enemy.color.opacity(0.55))
                                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.pixelInk, lineWidth: 2))
                                )
                        }
                    }
                }

                Button {
                    questViewModel.chooseQuest(quest)
                    questViewModel.startQuest()
                    onStart()
                } label: {
                    HStack {
                        Image(systemName: "play.fill")
                        Text(questViewModel.status == .running ? "Quest Active" : "Start Quest")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PixelButtonStyle(fill: Color.pixelGold))
                .disabled(questViewModel.status == .running)
            }
        }
    }
}
