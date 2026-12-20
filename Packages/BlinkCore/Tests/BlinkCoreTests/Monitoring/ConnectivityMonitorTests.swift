import Foundation
import Testing
@testable import BlinkCore

@MainActor
@Suite struct ConnectivityMonitorTests {
  @Test func outageIsAnnouncedOnceAndStored() async throws {
    let probe = FakeProbe()
    let store = try OutageHistoryStore(inMemory: true)
    let configuration = MonitorConfiguration(controlTargets: [URL(string: "https://example.com")!])
    let monitor = ConnectivityMonitor(configuration: configuration, probe: probe, store: store)
    let log = EventLog()
    monitor.onEvent = { log.append($0) }

    await monitor.checkNow()
    #expect(monitor.status == .online)

    probe.isUp.withLock { $0 = false }
    await monitor.checkNow()
    #expect(log.events.isEmpty)
    await monitor.checkNow()
    await monitor.checkNow()
    #expect(log.events.count == 1)

    probe.isUp.withLock { $0 = true }
    await monitor.checkNow()
    #expect(log.events.count == 2)
    #expect(monitor.outages.count == 1)
    #expect(try store.fetchAll().count == 1)
  }

  @Test func historyIsLoadedFromStoreOnStart() throws {
    let store = try OutageHistoryStore(inMemory: true)
    try store.save(Outage(startedAt: Date(timeIntervalSince1970: 100), endedAt: Date(timeIntervalSince1970: 160)))
    let monitor = ConnectivityMonitor(probe: FakeProbe(), store: store)
    #expect(monitor.outages.count == 1)
    #expect(monitor.isHistoryAvailable)
  }
}

@MainActor
@Suite struct CustomEndpointMonitoringTests {
  @Test func failingCustomEndpointDoesNotMakeTheConnectionOffline() async {
    let probe = FakeProbe()
    probe.downHosts.withLock { $0.insert("api.example.com") }
    let defaults = UserDefaults(suiteName: "blink.tests.\(UUID().uuidString)")!
    let settings = CustomEndpointSettings(defaults: defaults)
    settings.setText("https://api.example.com/health", at: 0)
    let configuration = MonitorConfiguration(controlTargets: [URL(string: "https://control.example")!])
    let monitor = ConnectivityMonitor(configuration: configuration, probe: probe, customEndpoints: settings)

    await monitor.checkNow()
    await monitor.checkNow()

    #expect(monitor.status == .online)
    #expect(monitor.customResults.count == 1)
    #expect(monitor.customResults.first?.succeeded == false)
  }
}
