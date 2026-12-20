import BlinkCore
import SwiftUI

struct OutageHistoryView: View {
  let outages: [Outage]
  let isAvailable: Bool

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text("Outage history")
        .font(.subheadline.bold())
      if !isAvailable {
        Text("History could not be saved or loaded.")
          .font(.caption)
          .foregroundStyle(.secondary)
      } else if outages.isEmpty {
        Text("No outages recorded.")
          .font(.caption)
          .foregroundStyle(.secondary)
      } else {
        DowntimeChartView(outages: outages)
        ForEach(outages.prefix(5)) { outage in
          OutageRowView(outage: outage)
        }
      }
    }
  }
}
