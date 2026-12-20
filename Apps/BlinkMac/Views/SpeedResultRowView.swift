import BlinkCore
import SwiftUI

struct SpeedResultRowView: View {
  let result: SpeedTestResult

  var body: some View {
    VStack(alignment: .leading, spacing: 2) {
      Text("Latest · \(result.date.formatted(date: .abbreviated, time: .shortened))")
        .font(.caption2)
        .foregroundStyle(.secondary)
      Text(
        "↓ \(result.downloadMbps.formatted(.number.precision(.fractionLength(1)))) Mbps  "
          + "↑ \(result.uploadMbps.formatted(.number.precision(.fractionLength(1)))) Mbps  "
          + "\(result.idleLatencyMs.formatted(.number.precision(.fractionLength(0)))) ms"
      )
      .font(.caption)
      Text("Latency under load: \(result.loadedLatencyMs.formatted(.number.precision(.fractionLength(0)))) ms"
        + (result.trigger == .scheduled ? " · scheduled" : "") + (result.viaVPN ? " · VPN" : ""))
        .font(.caption2)
        .foregroundStyle(.secondary)
    }
  }
}
