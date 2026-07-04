import SwiftData
import SwiftUI

struct MainGameView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var progressRecords: [PlayerProgressModel]
    @Query(sort: \ZoneModel.orderIndex) private var zones: [ZoneModel]
    @Query(sort: \ShopItemModel.name) private var shopItems: [ShopItemModel]
    @StateObject private var questViewModel = QuestViewModel()
    @State private var selectedMenu: GameMenu?
    @State private var completedReward: QuestReward?
    @State private var showingEarlyEndNotice = false
    @State private var jumpTrigger = 0

    private var progress: PlayerProgressModel? {
        progressRecords.first
    }

    private var currentZone: ZoneModel? {
        guard let progress else { return zones.first }
        return zones.first { $0.id == progress.currentZoneID } ?? zones.first
    }

    private var equippedItems: [ShopItemModel] {
        shopItems.filter(\.isEquipped)
    }

    private var selectedClass: CharacterClassModel {
        progress?.selectedCharacterClass ?? .mage
    }

    private var selectedBodyStyle: CharacterBodyStyle {
        progress?.selectedBodyStyle ?? .boy
    }

    private var equippedBackground: ShopItemModel? {
        equippedItems.first { $0.category == .backgrounds }
    }

    var body: some View {
        ZStack(alignment: .trailing) {
            if let progress {
                gameSurface(progress: progress)
            } else {
                ProgressView()
                    .tint(Color.pixelGold)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.pixelLeaf)
            }
        }
        .task {
            SwiftDataManager.seedIfNeeded(context: modelContext)
        }
        .onChange(of: questViewModel.completedQuest) { _, quest in
            guard let quest else { return }
            applyCompletion(for: quest)
        }
        .onChange(of: questViewModel.abandonedQuestName) { _, questName in
            showingEarlyEndNotice = questName != nil
        }
        .sheet(item: $selectedMenu) { menu in
            if let progress {
                sheet(for: menu, progress: progress)
            }
        }
        .fullScreenCover(item: $completedReward) { reward in
            QuestCompleteView(
                reward: reward,
                characterClass: selectedClass,
                bodyStyle: selectedBodyStyle,
                equippedItems: equippedItems,
                onContinue: {
                    completedReward = nil
                    questViewModel.resetAfterCompletion()
                }
            )
        }
        .alert("Quest ended early", isPresented: $showingEarlyEndNotice) {
            Button("OK") {
                questViewModel.abandonedQuestName = nil
            }
        } message: {
            Text("No major rewards were earned.")
        }
    }

    @ViewBuilder
    private func gameSurface(progress: PlayerProgressModel) -> some View {
        ZStack(alignment: .trailing) {
            ForestPathBackgroundView(
                zone: currentZone,
                isQuestActive: questViewModel.isRunning,
                equippedBackground: equippedBackground
            )
            .ignoresSafeArea()

            VStack(spacing: 10) {
                topHud(progress: progress)
                    .padding(.horizontal, 14)
                    .padding(.top, 10)

                Spacer(minLength: 0)

                sceneLayer
                    .frame(maxWidth: .infinity)
                    .frame(height: 330)
                    .padding(.trailing, 54)

                bottomQuestPanel(progress: progress)
                    .padding(.horizontal, 14)
                    .padding(.bottom, 12)
            }

            RightSideMenuView(selectedMenu: $selectedMenu)
                .padding(.trailing, 8)
                .padding(.top, 64)

            if progress.selectedCharacterClass == nil {
                starterOverlay(progress: progress)
            }
        }
        .contentShape(Rectangle())
        .simultaneousGesture(
            TapGesture().onEnded {
                jumpTrigger &+= 1
            }
        )
    }

    private func topHud(progress: PlayerProgressModel) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Button {
                    selectedMenu = .shop
                } label: {
                    PixelStatPill(iconName: "bag.fill", title: "Shop", value: "Open", fill: Color.pixelCream)
                }
                .buttonStyle(.plain)

                Button {
                    selectedMenu = .inventory
                } label: {
                    PixelStatPill(iconName: "backpack.fill", title: "Backpack", value: "\(shopItems.filter(\.isOwned).count)", fill: Color.pixelMint)
                }
                .buttonStyle(.plain)

                PixelStatPill(iconName: "bitcoinsign.circle.fill", title: "Coins", value: "\(progress.coins)", fill: Color.pixelGold)
            }

            ZoneProgressView(
                zone: currentZone,
                progressValue: currentZone?.progress ?? progress.currentZoneProgress
            )
        }
    }

    private var sceneLayer: some View {
        GeometryReader { proxy in
            ZStack {
                ForEach(questViewModel.enemies) { enemy in
                    PixelEnemyView(enemy: enemy)
                        .position(
                            x: proxy.size.width * (0.72 + enemy.lane * 0.42),
                            y: proxy.size.height * 0.63
                        )
                        .transition(.scale.combined(with: .opacity))
                }

                if questViewModel.isRunning && !questViewModel.enemies.isEmpty {
                    PixelTag(text: "Resisting distractions", fill: Color.pixelGold)
                        .position(x: proxy.size.width * 0.5, y: proxy.size.height * 0.08)
                }

                PixelCharacterView(
                    characterClass: selectedClass,
                    bodyStyle: selectedBodyStyle,
                    equippedItems: equippedItems,
                    isWalking: true,
                    isReacting: !questViewModel.enemies.isEmpty,
                    jumpTrigger: jumpTrigger,
                    size: min(224, proxy.size.width * 0.58)
                )
                .position(x: proxy.size.width * 0.42, y: proxy.size.height * 0.66)
            }
            .animation(.spring(response: 0.36, dampingFraction: 0.78), value: questViewModel.enemies)
        }
    }

    private func bottomQuestPanel(progress: PlayerProgressModel) -> some View {
        PixelPanel(fill: Color.pixelParchment) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    PixelHeaderText(
                        questViewModel.activeQuest?.name ?? questViewModel.selectedQuest.name,
                        subtitle: questViewModel.isRunning ? "Quest in progress" : "Ready for a focus quest"
                    )
                    Spacer(minLength: 8)
                    Text(questViewModel.displayTime)
                        .font(.system(size: 25, weight: .black, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(Color.pixelInk)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                }

                PixelProgressBar(
                    value: questViewModel.isRunning ? questViewModel.progressFraction : 0,
                    fill: questViewModel.isRunning ? Color.pixelGold : Color.pixelMint,
                    height: 20
                )

                HStack(spacing: 8) {
                    if questViewModel.isRunning {
                        Button {
                            questViewModel.endEarly()
                        } label: {
                            HStack {
                                Image(systemName: "xmark")
                                Text("End Early")
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PixelButtonStyle(fill: Color(hex: 0xD07A65)))
                    } else {
                        Button {
                            selectedMenu = .quests
                        } label: {
                            HStack {
                                Image(systemName: "book.closed.fill")
                                Text("Choose Quest")
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PixelButtonStyle(fill: Color.pixelCream))

                        Button {
                            questViewModel.startQuest()
                        } label: {
                            HStack {
                                Image(systemName: "play.fill")
                                Text("Start")
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PixelButtonStyle(fill: Color.pixelGold))
                        .disabled(progress.selectedCharacterClass == nil)
                    }
                }
            }
        }
    }

    private func starterOverlay(progress: PlayerProgressModel) -> some View {
        ZStack {
            Color.pixelInk.opacity(0.54)
                .ignoresSafeArea()

            PixelPanel(fill: Color.pixelCream) {
                VStack(spacing: 14) {
                    Text("CHOOSE STARTER CLASS")
                        .font(.system(size: 20, weight: .black, design: .rounded))
                        .foregroundStyle(Color.pixelInk)
                        .multilineTextAlignment(.center)

                    bodyStylePicker(progress: progress)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(CharacterClassModel.allCases) { characterClass in
                            Button {
                                progress.selectedCharacterClass = characterClass
                                progress.lastUpdatedAt = .now
                                try? modelContext.save()
                            } label: {
                                VStack(spacing: 7) {
                                    PixelCharacterView(
                                        characterClass: characterClass,
                                        bodyStyle: progress.selectedBodyStyle,
                                        equippedItems: equippedItems,
                                        isWalking: true,
                                        isReacting: false,
                                        size: 86
                                    )
                                    Text(characterClass.title)
                                        .font(.system(size: 13, weight: .black, design: .rounded))
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(PixelButtonStyle(fill: Color.pixelParchment))
                        }
                    }
                }
            }
            .padding(18)
        }
    }

    private func bodyStylePicker(progress: PlayerProgressModel) -> some View {
        HStack(spacing: 8) {
            ForEach(CharacterBodyStyle.allCases) { bodyStyle in
                Button {
                    progress.selectedBodyStyle = bodyStyle
                    progress.lastUpdatedAt = .now
                    try? modelContext.save()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: bodyStyle.iconName)
                        Text(bodyStyle.title)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(
                    PixelButtonStyle(
                        fill: progress.selectedBodyStyle == bodyStyle ? Color.pixelGold : Color.pixelParchment
                    )
                )
            }
        }
    }

    @ViewBuilder
    private func sheet(for menu: GameMenu, progress: PlayerProgressModel) -> some View {
        switch menu {
        case .quests:
            QuestSelectionView(questViewModel: questViewModel) {
                selectedMenu = nil
            }
        case .shop:
            ShopView(progress: progress)
        case .character:
            CharacterCustomizationView(progress: progress)
        case .inventory:
            InventoryView()
        case .zones:
            ZonesView(progress: progress)
        case .settings:
            SettingsView(progress: progress)
        }
    }

    private func applyCompletion(for quest: QuestModel) {
        guard let progress else { return }

        let foundItemName = grantFoundItemIfNeeded(for: quest, completedQuests: progress.completedQuests)
        advanceZoneProgress(by: quest.zoneProgress, progress: progress)

        progress.coins += quest.rewardCoins
        progress.completedQuests += 1
        progress.totalFocusMinutes += quest.durationMinutes
        progress.lastUpdatedAt = .now

        completedReward = QuestReward(
            questName: quest.name,
            coins: quest.rewardCoins,
            xp: quest.rewardXP,
            zoneProgress: quest.zoneProgress,
            itemFoundName: foundItemName,
            completedAt: .now
        )

        try? modelContext.save()
    }

    private func advanceZoneProgress(by gain: Int, progress: PlayerProgressModel) {
        guard !zones.isEmpty else { return }

        var remainingGain = gain
        var activeIndex = zones.firstIndex { $0.id == progress.currentZoneID } ?? 0

        while remainingGain > 0 && activeIndex < zones.count {
            let zone = zones[activeIndex]
            zone.isUnlocked = true

            let needed = max(100 - zone.progress, 0)
            if needed > 0 {
                let added = min(needed, remainingGain)
                zone.progress += added
                remainingGain -= added
            }

            if zone.progress >= 100, activeIndex + 1 < zones.count {
                let nextZone = zones[activeIndex + 1]
                nextZone.isUnlocked = true
                progress.currentZoneID = nextZone.id
                progress.currentZoneProgress = nextZone.progress
                activeIndex += 1
            } else {
                progress.currentZoneID = zone.id
                progress.currentZoneProgress = zone.progress
                remainingGain = 0
            }
        }
    }

    private func grantFoundItemIfNeeded(for quest: QuestModel, completedQuests: Int) -> String? {
        let shouldFindItem = quest.durationMinutes >= 45 || (completedQuests + 1).isMultiple(of: 3)
        guard shouldFindItem else { return nil }

        let item = shopItems
            .filter { !$0.isOwned && $0.price > 0 }
            .sorted { $0.price < $1.price }
            .first

        item?.isOwned = true
        return item?.name
    }
}
