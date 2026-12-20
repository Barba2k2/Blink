import BlinkCore
import SwiftUI

struct StatusMenuView: View {
  let monitor: ConnectivityMonitor
  let notifications: NotificationService
  let launchAtLogin: LaunchAtLoginService
  let diagnostics: NetworkDiagnosticsService
  let networkInfo: NetworkInfoService
  let integrationSettings: IntegrationSettings
  let integrations: IntegrationDispatcher
  let speedTests: SpeedTestService
  let deviceScan: DeviceScanService
  let pairing: PairingService
  @AppStorage("theme") private var theme = ThemeChoice.system

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      Label(StatusTextHelper.title(for: monitor.status), systemImage: StatusSymbolHelper.symbolName(for: monitor.status))
        .font(.headline)
      if let checkedAt = monitor.lastCheckedAt {
        Text("Last check \(checkedAt.formatted(date: .omitted, time: .standard))")
          .font(.caption)
          .foregroundStyle(.secondary)
      }
      ForEach(monitor.lastRound, id: \.target) { result in
        Label(result.target.host() ?? result.target.absoluteString, systemImage: result.succeeded ? "checkmark.circle" : "xmark.circle")
          .font(.caption)
      }
      Divider()
      DiagnosisView(diagnostics: diagnostics) {
        Task {
          await monitor.checkNow()
          await diagnostics.run(internetReachable: monitor.lastRound.contains(where: \.succeeded))
        }
      }
      Divider()
      CustomEndpointsView(settings: monitor.customEndpoints, results: monitor.customResults)
      Divider()
      NetworkInfoView(service: networkInfo)
      Divider()
      DeviceListView(service: deviceScan, info: networkInfo.info)
      Divider()
      PairingView(service: pairing)
      Divider()
      IntegrationsView(settings: integrationSettings, dispatcher: integrations)
      Divider()
      SpeedTestView(service: speedTests, viaVPN: networkInfo.info?.isVPNLikelyActive ?? false)
      Divider()
      ReliabilityView(score: monitor.reliabilityScore)
      OutageHistoryView(outages: monitor.outages, isAvailable: monitor.isHistoryAvailable)
      if notifications.permission == .blocked {
        Divider()
        NotificationsBlockedView()
      }
      Divider()
      LaunchAtLoginView(service: launchAtLogin)
      ThemePickerView(choice: $theme)
      Divider()
      Button("Check now") { Task { await monitor.checkNow() } }
      Button("Quit Blink") { NSApplication.shared.terminate(nil) }
    }
    .padding(12)
    .frame(width: 280)
    .preferredColorScheme(theme.colorScheme)
    .task {
      await notifications.refreshPermission()
      launchAtLogin.refresh()
    }
  }
}
