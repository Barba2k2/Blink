import Foundation
import Testing
@testable import BlinkCore

@Suite struct AlertMessageHelperTests {
  @Test func durationFormats() {
    #expect(DurationTextHelper.text(seconds: 45) == "45 s")
    #expect(DurationTextHelper.text(seconds: 134) == "2 min 14 s")
    #expect(DurationTextHelper.text(seconds: 120) == "2 min")
    #expect(DurationTextHelper.text(seconds: 3780) == "1 h 3 min")
    #expect(DurationTextHelper.text(seconds: -5) == "0 s")
  }

  @Test func recoveryMessageCarriesRealDuration() {
    let outage = Outage(startedAt: Date(timeIntervalSince1970: 0), endedAt: Date(timeIntervalSince1970: 134))
    let message = AlertMessageHelper.message(for: .recovered(outage))
    #expect(message.title == "Connection restored")
    #expect(message.body == "Back online after 2 min 14 s.")
  }

  @Test func offlineMessageDoesNotClaimWifiState() {
    let message = AlertMessageHelper.message(for: .wentOffline(since: Date()))
    #expect(message.title == "No internet access")
    #expect(!message.body.contains("Wi-Fi"))
  }
}
