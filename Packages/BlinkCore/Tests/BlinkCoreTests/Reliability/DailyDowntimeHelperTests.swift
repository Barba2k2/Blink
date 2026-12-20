import Foundation
import Testing

@testable import BlinkCore

@Suite struct DailyDowntimeHelperTests {
  private var calendar: Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
    return calendar
  }

  private let now = Date(timeIntervalSince1970: 1_800_000_000 + 43_200)

  @Test func returnsOneEntryPerDayTodayLast() {
    let totals = DailyDowntimeHelper.totals(outages: [], days: 30, now: now, calendar: calendar)
    #expect(totals.count == 30)
    #expect(totals.last?.day == calendar.startOfDay(for: now))
    #expect(totals.allSatisfy { $0.seconds == 0 })
  }

  @Test func outageCrossingMidnightIsSplit() {
    let midnight = calendar.startOfDay(for: now)
    let outage = Outage(startedAt: midnight.addingTimeInterval(-600), endedAt: midnight.addingTimeInterval(300))
    let totals = DailyDowntimeHelper.totals(outages: [outage], days: 2, now: now, calendar: calendar)
    #expect(totals.map(\.seconds) == [600, 300])
  }

  @Test func outagesOutsideWindowAreIgnored() {
    let old = Outage(startedAt: now.addingTimeInterval(-90 * 86_400), endedAt: now.addingTimeInterval(-90 * 86_400 + 60))
    #expect(DailyDowntimeHelper.totals(outages: [old], days: 30, now: now, calendar: calendar).allSatisfy { $0.seconds == 0 })
  }
}
