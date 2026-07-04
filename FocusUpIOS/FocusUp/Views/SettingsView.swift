import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    let progress: PlayerProgressModel

    var body: some View {
        PixelSheetChrome(title: "Settings") {
            ScrollView {
                VStack(spacing: 14) {
                    PixelPanel {
                        VStack(spacing: 12) {
                            Toggle(isOn: Binding(
                                get: { progress.soundEnabled },
                                set: { newValue in
                                    progress.soundEnabled = newValue
                                    progress.lastUpdatedAt = .now
                                    try? modelContext.save()
                                }
                            )) {
                                HStack {
                                    Image(systemName: progress.soundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                                    Text("Sound")
                                        .font(.system(size: 15, weight: .black, design: .rounded))
                                        .foregroundStyle(Color.pixelInk)
                                }
                            }
                            .toggleStyle(.switch)
                        }
                    }

                    PixelPanel {
                        VStack(alignment: .leading, spacing: 10) {
                            PixelHeaderText("Focus-Up")
                            statLine("Completed quests", "\(progress.completedQuests)")
                            statLine("Focus minutes", "\(progress.totalFocusMinutes)")
                            statLine("Coins", "\(progress.coins)")
                        }
                    }
                }
                .padding(16)
                .padding(.bottom, 28)
            }
        }
    }

    private func statLine(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(Color.pixelInk.opacity(0.7))
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundStyle(Color.pixelInk)
        }
    }
}
