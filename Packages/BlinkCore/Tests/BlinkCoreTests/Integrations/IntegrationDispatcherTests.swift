import Foundation
import Testing
@testable import BlinkCore

@MainActor
@Suite struct IntegrationDispatcherTests {
  private let outage = Outage(startedAt: Date(timeIntervalSince1970: 0), endedAt: Date(timeIntervalSince1970: 60))

  private func configuredSettings() -> IntegrationSettings {
    let settings = IntegrationSettings(secrets: MemorySecrets())
    settings.set("https://ntfy.sh/topic", for: .ntfyURL)
    return settings
  }

  @Test func sendsOnRecoveryOnly() async {
    let transport = RecordingTransport()
    let dispatcher = IntegrationDispatcher(settings: configuredSettings(), transport: transport)
    await dispatcher.notify(.wentOffline(since: Date()))
    #expect(transport.sent.withLock { $0.isEmpty })
    await dispatcher.notify(.recovered(outage))
    #expect(transport.sent.withLock { $0.count } == 1)
  }

  @Test func failureIsRecordedThenClearedOnSuccess() async {
    let transport = RecordingTransport()
    transport.failing.withLock { $0 = true }
    let dispatcher = IntegrationDispatcher(settings: configuredSettings(), transport: transport)
    await dispatcher.notify(.recovered(outage))
    #expect(dispatcher.failedKinds == [.ntfy])
    transport.failing.withLock { $0 = false }
    await dispatcher.notify(.recovered(outage))
    #expect(dispatcher.failedKinds.isEmpty)
  }

  @Test func settingsPersistThroughTheSecretStore() {
    let secrets = MemorySecrets()
    IntegrationSettings(secrets: secrets).set("https://hooks.example.com/x", for: .webhookURL)
    #expect(IntegrationSettings(secrets: secrets).value(.webhookURL) == "https://hooks.example.com/x")
  }
}
