import SwiftData
import SwiftUI

struct ZonesView: View {
    @Query(sort: \ZoneModel.orderIndex) private var zones: [ZoneModel]
    let progress: PlayerProgressModel

    var body: some View {
        PixelSheetChrome(title: "Zones") {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(zones) { zone in
                        zoneRow(zone)
                    }
                }
                .padding(16)
                .padding(.bottom, 28)
            }
        }
    }

    private func zoneRow(_ zone: ZoneModel) -> some View {
        PixelPanel(fill: zone.id == progress.currentZoneID ? Color.pixelCream : Color.pixelParchment) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(zone.isUnlocked ? zoneColor(zone.paletteKey) : Color(hex: 0x8C7D73))
                        .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.pixelInk, lineWidth: 3))
                    Image(systemName: zone.isUnlocked ? "map.fill" : "lock.fill")
                        .font(.system(size: 20, weight: .black))
                        .foregroundStyle(Color.pixelInk)
                }
                .frame(width: 58, height: 58)

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(zone.name)
                            .font(.system(size: 15, weight: .black, design: .rounded))
                            .foregroundStyle(Color.pixelInk)
                            .lineLimit(1)
                            .minimumScaleFactor(0.74)
                        if zone.id == progress.currentZoneID {
                            PixelTag(text: "Traveling", fill: Color.pixelGold)
                        }
                    }

                    Text(zone.summary)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.pixelInk.opacity(0.7))
                        .lineLimit(2)

                    PixelProgressBar(value: Double(zone.progress) / 100, fill: zone.isUnlocked ? Color.pixelMint : Color(hex: 0x998A7D), height: 15)
                }
            }
        }
        .opacity(zone.isUnlocked ? 1 : 0.72)
    }

    private func zoneColor(_ key: String) -> Color {
        switch key {
        case "library": Color(hex: 0xC59B69)
        case "village": Color(hex: 0x8292C9)
        case "cave": Color(hex: 0x85C8D1)
        case "garden": Color(hex: 0xA4C875)
        default: Color.pixelLeaf
        }
    }
}
