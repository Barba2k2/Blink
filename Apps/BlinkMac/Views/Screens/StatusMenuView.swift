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
    VStack(spacing: 10) {
      StatusHeroView(status: monitor.status, lastCheckedAt: monitor.lastCheckedAt)
      VStack(alignment: .leading, spacing: 6) {
        ForEach(monitor.lastRound, id: \.target) { result in
          Label(
            result.target.host() ?? result.target.absoluteString,
            systemImage: result.succeeded ? "checkmark.circle.fill" : "xmark.circle.fill"
          )
            .font(.caption)
            .foregroundStyle(result.succeeded ? Color.green : Color.red)
        }
      }
      .glassCard()
      VStack(alignment: .leading, spacing: 8) {
        DiagnosisView(diagnostics: diagnostics) {
          Task {
            await monitor.checkNow()
            await diagnostics.run(internetReachable: monitor.lastRound.contains(where: \.succeeded))
          }
        }
        Divider()
        CustomEndpointsView(settings: monitor.customEndpoints, results: monitor.customResults)
      }
      .glassCard()
      VStack(alignment: .leading, spacing: 8) {
        NetworkInfoView(service: networkInfo)
        Divider()
        DeviceListView(service: deviceScan, info: networkInfo.info)
      }
      .glassCard()
      VStack(alignment: .leading, spacing: 8) {
        PairingView(service: pairing)
        Divider()
        IntegrationsView(settings: integrationSettings, dispatcher: integrations)
      }
      .glassCard()
      SpeedTestView(service: speedTests, viaVPN: networkInfo.info?.isVPNLikelyActive ?? false)
        .glassCard()
      VStack(alignment: .leading, spacing: 8) {
        ReliabilityView(score: monitor.reliabilityScore)
        OutageHistoryView(outages: monitor.outages, isAvailable: monitor.isHistoryAvailable)
      }
      .glassCard()
      if notifications.permission == .blocked {
        NotificationsBlockedView().glassCard()
      }
      VStack(alignment: .leading, spacing: 8) {
        LaunchAtLoginView(service: launchAtLogin)
        ThemePickerView(choice: $theme)
      }
      .glassCard()
      HStack(spacing: 8) {
        Button { Task { await monitor.checkNow() } } label: {
          Text("Check now").frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        Button { NSApplication.shared.terminate(nil) } label: {
          Text("Quit Blink").frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
        .controlSize(.large)
      }
    }
    .padding(14)
    .frame(width: 320)
    .background(alignment: .top) {
      LinearGradient(colors: [StatusTintHelper.tint(for: monitor.status).opacity(0.3), .clear], startPoint: .top, endPoint: .bottom)
        .frame(height: 260)
    }
    .preferredColorScheme(theme.colorScheme)
    .task {
      await notifications.refreshPermission()
      launchAtLogin.refresh()
    }
  }
}
