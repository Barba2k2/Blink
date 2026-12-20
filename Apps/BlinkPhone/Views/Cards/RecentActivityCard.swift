import BlinkCore
import SwiftUI

struct RecentActivityCard: View {
  let rows: [TimelineRow]

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      Text("Recent activity").font(.headline)
      if rows.isEmpty {
        Text("Changes in your Mac's connection will show up here.")
          .font(.subheadline)
          .foregroundStyle(.secondary)
      } else {
        VStack(spacing: 0) {
          ForEach(rows) { row in
            TimelineRowView(row: row, showsRail: row.id != rows.last?.id)
          }
        }
      }
    }
    .padding(20)
    .frame(maxWidth: .infinity, alignment: .leading)
    .glassCard()
  }
}
