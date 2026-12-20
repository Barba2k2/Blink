import BlinkCore
import SwiftUI

struct SpeedAveragesRowView: View {
  let title: String
  let averages: SpeedAverages

  var body: some View {
    HStack {
      Text(title)
        .foregroundStyle(.secondary)
      Spacer()
      Text(
        "↓ \(averages.downloadMbps.formatted(.number.precision(.fractionLength(1)))) "
          + "↑ \(averages.uploadMbps.formatted(.number.precision(.fractionLength(1)))) (\(averages.count))"
      )
    }
    .font(.caption2)
  }
}
