import Foundation
import Testing

@testable import BlinkCore

@Suite struct StatusTimelineHelperTests {
  private let base = Date(timeIntervalSince1970: 1_800_000_000)
  private var calendar: Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
    return calendar
  }

  private func event(_ kind: StatusEventKind, _ offset: TimeInterval) -> StatusEvent {
    StatusEvent(kind: kind, date: base.addingTimeInterval(offset))
  }

  @Test func offlineRowGetsItsDuration() {
    let events = [event(.connected, 0), event(.offline, 100), event(.online, 220)]
    let rows = StatusTimelineHelper.rows(events, now: base.addingTimeInterval(500))
    #expect(rows.first?.event.kind == .online)
    #expect(rows.first { $0.event.kind == .offline }?.duration == 120)
    #expect(rows.first { $0.event.kind == .offline }?.isOngoing == false)
  }

  @Test func openOutageRunsToNowAndIsOngoing() {
    let rows = StatusTimelineHelper.rows([event(.offline, 100)], now: base.addingTimeInterval(160))
    #expect(rows.first?.duration == 60)
    #expect(rows.first?.isOngoing == true)
  }

  @Test func lostEndsAnOutageAtTheLastKnownMoment() {
    let rows = StatusTimelineHelper.rows([event(.offline, 0), event(.lost, 30), event(.online, 90)], now: base.addingTimeInterval(200))
    #expect(rows.first { $0.event.kind == .offline }?.duration == 30)
  }

  @Test func summaryCountsOutagesInWindow() {
    let events = [event(.offline, 0), event(.online, 60), event(.offline, 1000), event(.online, 1100)]
    let summary = StatusTimelineHelper.summary(events, days: 7, now: base.addingTimeInterval(2000), calendar: calendar)
    #expect(summary.outageCount == 2)
    #expect(summary.totalSeconds == 160)
    #expect(summary.lastOutage?.duration == 100)
  }

  @Test func summaryIgnoresOutagesBeforeTheWindow() {
    let events = [event(.offline, -10 * 86_400), event(.online, -10 * 86_400 + 60)]
    #expect(StatusTimelineHelper.summary(events, days: 7, now: base, calendar: calendar).outageCount == 0)
  }

  @Test func daysGroupNewestFirst() {
    let events = [event(.offline, 0), event(.online, 100), event(.offline, 90_000)]
    let rows = StatusTimelineHelper.rows(events, now: base.addingTimeInterval(100_000))
    let days = StatusTimelineHelper.days(rows, calendar: calendar)
    #expect(days.count == 2)
    #expect(days[0].day > days[1].day)
  }
}
