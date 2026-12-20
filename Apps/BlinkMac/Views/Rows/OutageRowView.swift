import BlinkCore
import SwiftUI

struct OutageRowView: View {
  let outage: Outage

  var body: some View {
    HStack {
      Text(outage.startedAt.formatted(date: .abbreviated, time: .shortened))
      Spacer()
      Text(DurationTextHelper.text(seconds: outage.duration))
        .foregroundStyle(.secondary)
    }
    .font(.caption)
  }
}
