import BlinkCore
import SwiftUI

struct SpeedTestView: View {
  let service: SpeedTestService
  let viaVPN: Bool

  var body: some View {
    DisclosureGroup("Speed test") {
      VStack(alignment: .leading, spacing: 4) {
        if let latest = service.results.first {
          SpeedResultRowView(result: latest)
        }
        if let week = service.averages7Days {
          SpeedAveragesRowView(title: "7-day average", averages: week)
        }
        if let month = service.averages30Days {
          SpeedAveragesRowView(title: "30-day average", averages: month)
        }
        if service.results.isEmpty {
          Text("No speed tests yet.")
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
        if service.lastRunFailed {
          Label("The last test failed.", systemImage: "exclamationmark.triangle")
            .font(.caption2)
        }
        Button(SpeedPhaseTextHelper.buttonTitle(for: service.phase)) {
          Task { await service.run(trigger: .manual, viaVPN: viaVPN) }
        }
        .font(.caption)
        .disabled(service.isRunning)
        Picker("Schedule", selection: Binding(get: { service.schedule }, set: { service.setSchedule($0) })) {
          ForEach(SpeedTestSchedule.allCases, id: \.self) { schedule in
            Text(schedule.rawValue.capitalized).tag(schedule)
          }
        }
        .font(.caption)
        Text("Uses speed.cloudflare.com. Tests with a VPN active are marked.")
          .font(.caption2)
          .foregroundStyle(.secondary)
      }
    }
    .font(.caption)
  }
}
