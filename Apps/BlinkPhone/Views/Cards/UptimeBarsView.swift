import BlinkCore
import SwiftUI

struct UptimeBarsView: View {
  let days: [DayDowntime]
  private let barHeight: CGFloat = 64

  var body: some View {
    HStack(alignment: .bottom, spacing: 10) {
      ForEach(days) { entry in
        VStack(spacing: 8) {
          ZStack(alignment: .bottom) {
            Rectangle().fill(Color.green.opacity(0.8))
            if entry.seconds > 0 {
              Rectangle().fill(Color.red).frame(height: max(8, barHeight * min(1, entry.seconds / 86_400)))
            }
          }
          .frame(height: barHeight)
          .clipShape(Capsule())
          Text(entry.day, format: .dateTime.weekday(.narrow))
            .font(.caption2.weight(.medium))
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
      }
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("Last 7 days")
  }
}
