import Foundation
import Testing
@testable import BlinkCore

@MainActor
@Suite struct CustomEndpointSettingsTests {
  private func isolatedDefaults() -> UserDefaults {
    let suite = "blink.tests.\(UUID().uuidString)"
    return UserDefaults(suiteName: suite)!
  }

  @Test func persistsAcrossInstances() {
    let defaults = isolatedDefaults()
    CustomEndpointSettings(defaults: defaults).setText("https://api.example.com/health", at: 0)
    let reloaded = CustomEndpointSettings(defaults: defaults)
    #expect(reloaded.texts[0] == "https://api.example.com/health")
    #expect(reloaded.targets.count == 1)
  }

  @Test func outOfRangeIndexIsIgnored() {
    let settings = CustomEndpointSettings(defaults: isolatedDefaults())
    settings.setText("https://a.example", at: 5)
    #expect(settings.targets.isEmpty)
  }
}
