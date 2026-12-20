import Foundation
import Testing

@testable import BlinkCore

@Suite struct SilenceWatchdogTests {
  private let start = Date(timeIntervalSince1970: 1_800_000_000)

  @Test func waitsBeforeFirstMessage() {
    #expect(SilenceWatchdog().state(now: start) == .waiting)
  }

  @Test func receivingUntilLimitThenNoCommunication() {
    var watchdog = SilenceWatchdog()
    watchdog.received(at: start)
    #expect(watchdog.state(now: start.addingTimeInterval(15)) == .receiving)
    #expect(watchdog.state(now: start.addingTimeInterval(15.1)) == .noCommunication)
  }

  @Test func newMessageRecovers() {
    var watchdog = SilenceWatchdog()
    watchdog.received(at: start)
    watchdog.received(at: start.addingTimeInterval(40))
    #expect(watchdog.state(now: start.addingTimeInterval(41)) == .receiving)
  }
}
