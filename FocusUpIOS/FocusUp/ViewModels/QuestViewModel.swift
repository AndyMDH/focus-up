import Combine
import CoreGraphics
import Foundation

@MainActor
final class QuestViewModel: ObservableObject {
    @Published var selectedQuest: QuestModel = GameContent.quests[0] {
        didSet {
            guard status == .idle else { return }
            remainingSeconds = selectedQuest.durationSeconds
        }
    }

    @Published private(set) var activeQuest: QuestModel?
    @Published private(set) var status: QuestRunStatus = .idle
    @Published private(set) var remainingSeconds: Int = GameContent.quests[0].durationSeconds
    @Published private(set) var enemies: [EnemyInstance] = []
    @Published var completedQuest: QuestModel?
    @Published var abandonedQuestName: String?

    private var timer: Timer?
    private var startedAt: Date?
    private var nextEnemySpawnSecond = 5

    var isRunning: Bool { status == .running }

    var progressFraction: Double {
        guard let activeQuest else { return 0 }
        let total = max(activeQuest.durationSeconds, 1)
        return min(max(Double(total - remainingSeconds) / Double(total), 0), 1)
    }

    var displayTime: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    func chooseQuest(_ quest: QuestModel) {
        guard status != .running else { return }
        selectedQuest = quest
        activeQuest = nil
        completedQuest = nil
        abandonedQuestName = nil
        enemies = []
        remainingSeconds = quest.durationSeconds
        status = .idle
    }

    func startQuest() {
        guard status != .running else { return }
        completedQuest = nil
        abandonedQuestName = nil
        activeQuest = selectedQuest
        remainingSeconds = selectedQuest.durationSeconds
        status = .running
        enemies = []
        startedAt = .now
        nextEnemySpawnSecond = 4
        spawnEnemy()
        startTimer()
    }

    func endEarly() {
        guard status == .running else { return }
        let questName = activeQuest?.name ?? selectedQuest.name
        stopTimer()
        activeQuest = nil
        status = .idle
        enemies = []
        remainingSeconds = selectedQuest.durationSeconds
        abandonedQuestName = questName
    }

    func resetAfterCompletion() {
        stopTimer()
        activeQuest = nil
        completedQuest = nil
        status = .idle
        enemies = []
        remainingSeconds = selectedQuest.durationSeconds
        startedAt = nil
    }

    private func startTimer() {
        stopTimer()
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        guard status == .running, let activeQuest else { return }

        remainingSeconds = max(remainingSeconds - 1, 0)
        let elapsed = activeQuest.durationSeconds - remainingSeconds

        if elapsed >= nextEnemySpawnSecond {
            spawnEnemy()
            nextEnemySpawnSecond += Int.random(in: 11...19)
        }

        enemies.removeAll { enemy in
            Date().timeIntervalSince(enemy.spawnedAt) > 9
        }

        if remainingSeconds == 0 {
            completeQuest(activeQuest)
        }
    }

    private func completeQuest(_ quest: QuestModel) {
        stopTimer()
        status = .completed
        remainingSeconds = 0
        enemies = []
        completedQuest = quest
    }

    private func spawnEnemy() {
        let quest = activeQuest ?? selectedQuest
        guard let kind = quest.possibleEnemies.randomElement() else {
            return
        }

        enemies.append(
            EnemyInstance(
                kind: kind,
                lane: CGFloat.random(in: -0.34...0.34),
                scale: CGFloat.random(in: 0.82...1.08),
                spawnedAt: .now
            )
        )
    }
}
