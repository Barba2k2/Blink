import BlinkCore
import SwiftUI
import UserNotifications

@main
struct BlinkMacApp: App {
  @State private var monitor: ConnectivityMonitor
  @State private var notifications: NotificationService
  @State private var launchAtLogin = LaunchAtLoginService()
  @State private var diagnostics: NetworkDiagnosticsService
  @State private var networkInfo: NetworkInfoService
  @State private var integrationSettings: IntegrationSettings
  @State private var integrations: IntegrationDispatcher
  @State private var speedTests: SpeedTestService
  @State private var deviceScan = DeviceScanService()
  @State private var pairing: PairingService
  private let notificationActions = NotificationActionHandler()

  var body: some Scene {
    MenuBarExtra {
      StatusMenuView(
        monitor: monitor,
        notifications: notifications,
        launchAtLogin: launchAtLogin,
        diagnostics: diagnostics,
        networkInfo: networkInfo,
        integrationSettings: integrationSettings,
        integrations: integrations,
        speedTests: speedTests,
        deviceScan: deviceScan,
        pairing: pairing
      )
    } label: {
      Image(systemName: StatusSymbolHelper.symbolName(for: monitor.status))
    }
    .menuBarExtraStyle(.window)
  }

  init() {
    let notifications = NotificationService()
    let diagnostics = NetworkDiagnosticsService()
    let integrationSettings = IntegrationSettings()
    let integrations = IntegrationDispatcher(settings: integrationSettings)
    let store: OutageHistoryStore?
    do {
      store = try OutageHistoryStore()
    } catch {
      store = nil
    }
    let monitor = ConnectivityMonitor(store: store)
    let speedTests = SpeedTestService(store: store.map { SpeedTestStore(database: $0.database) })
    let networkInfo = NetworkInfoService()
    let pairing = PairingService()
    monitor.onEvent = { event in
      Task { await pairing.notify(event) }
      notifications.notify(event)
      Task { await integrations.notify(event) }
      Task { await diagnostics.run(internetReachable: event.isRecovery) }
    }
    _notifications = State(initialValue: notifications)
    _diagnostics = State(initialValue: diagnostics)
    _integrationSettings = State(initialValue: integrationSettings)
    _integrations = State(initialValue: integrations)
    _speedTests = State(initialValue: speedTests)
    _networkInfo = State(initialValue: networkInfo)
    _pairing = State(initialValue: pairing)
    _monitor = State(initialValue: monitor)
    UNUserNotificationCenter.current().delegate = notificationActions
    Task {
      await notifications.requestAuthorization()
      monitor.start()
      await pairing.start()
      while !Task.isCancelled {
        await pairing.setStatus(monitor.status)
        await networkInfo.refreshLocal()
        await speedTests.runIfDue(
          isOnline: monitor.status == .online,
          viaVPN: networkInfo.info?.isVPNLikelyActive ?? false
        )
        try? await Task.sleep(for: .seconds(60))
      }
    }
  }
}
