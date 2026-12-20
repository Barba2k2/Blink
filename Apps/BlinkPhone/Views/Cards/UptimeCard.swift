import BlinkCore
import SwiftUI

struct UptimeCard: View {
  let days: [DayDowntime]

  var body: some View {
    let uptime = UptimeHelper.uptime(days)
    VStack(alignment: .leading, spacing: 18) {
      HStack(alignment: .firstTextBaseline) {
        VStack(alignment: .leading, spacing: 2) {
          Text("Uptime").font(.headline)
          Text("Last 7 days").font(.footnote).foregroundStyle(.secondary)
        }
        Spacer()
        Text(uptime, format: .percent.precision(.fractionLength(1)))
          .font(.system(size: 34, weight: .bold, design: .rounded))
          .monospacedDigit()
          .foregroundStyle(uptime > 0.99 ? Color.green : uptime > 0.95 ? Color.orange : Color.red)
      }
      UptimeBarsView(days: days)
    }
    .padding(20)
    .glassCard()
  }
}
