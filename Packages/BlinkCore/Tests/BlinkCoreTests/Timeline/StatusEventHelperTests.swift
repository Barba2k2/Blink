import Foundation
import Testing

@testable import BlinkCore

@Suite struct StatusEventHelperTests {
  private let date = Date(timeIntervalSince1970: 1_800_000_000)

  private func kind(_ old: MacLinkState, _ new: MacLinkState) -> StatusEventKind? {
    StatusEventHelper.event(from: old, to: new, at: date)?.kind
  }

  @Test func transitionsMapToEvents() {
    #expect(kind(.searching, .online) == .connected)
    #expect(kind(.offline, .online) == .online)
    #expect(kind(.noCommunication, .online) == .connected)
    #expect(kind(.online, .offline) == .offline)
    #expect(kind(.online, .noCommunication) == .lost)
    #expect(kind(.online, .searching) == nil)
  }

  @Test func linkStateFollowsWatchdogAndLastKind() {
    #expect(MacLinkStateHelper.state(watchdog: .waiting, lastKind: nil) == .searching)
    #expect(MacLinkStateHelper.state(watchdog: .receiving, lastKind: .offline) == .offline)
    #expect(MacLinkStateHelper.state(watchdog: .receiving, lastKind: .online) == .online)
    #expect(MacLinkStateHelper.state(watchdog: .noCommunication, lastKind: .offline) == .noCommunication)
  }

  @MainActor @Test func storeKeepsNewestAndPersists() {
    let defaults = UserDefaults(suiteName: "blink.test.\(UUID().uuidString)") ?? .standard
    let store = StatusEventStore(defaults: defaults)
    for index in 0..<(StatusEventStore.limit + 5) { store.append(StatusEvent(kind: .online, date: date.addingTimeInterval(Double(index)))) }
    #expect(store.events.count == StatusEventStore.limit)
    #expect(StatusEventStore(defaults: defaults).events.count == StatusEventStore.limit)
    store.clear()
    #expect(StatusEventStore(defaults: defaults).events.isEmpty)
  }
}
