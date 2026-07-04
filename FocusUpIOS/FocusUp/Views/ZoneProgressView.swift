import SwiftUI

struct ZoneProgressView: View {
    let zone: ZoneModel?
    let progressValue: Int

    var body: some View {
        PixelPanel(fill: Color.pixelCream) {
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("CURRENT ZONE")
                            .font(.system(size: 9, weight: .black, design: .rounded))
                            .foregroundStyle(Color.pixelInk.opacity(0.62))
                        Text(zone?.name ?? "Forest Path")
                            .font(.system(size: 16, weight: .black, design: .rounded))
                            .foregroundStyle(Color.pixelInk)
                            .lineLimit(1)
                            .minimumScaleFactor(0.74)
                    }
                    Spacer()
                    PixelTag(text: "\(progressValue)%", fill: Color.pixelGold)
                }

                PixelProgressBar(value: Double(progressValue) / 100, fill: Color.pixelLeaf, height: 18)
            }
        }
    }
}
