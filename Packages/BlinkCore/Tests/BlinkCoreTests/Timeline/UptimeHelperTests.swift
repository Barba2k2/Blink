import Foundation
import Testing

@testable import BlinkCore

@Suite struct UptimeHelperTests {
  private var calendar: Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
    return calendar
  }

  private let noon = Date(timeIntervalSince1970: 1_800_014_400)

  private func event(_ kind: StatusEventKind, _ offset: TimeInterval) -> StatusEvent {
    StatusEvent(kind: kind, date: noon.addingTimeInterval(offset))
  }

  @Test func returnsSevenDaysOldestFirst() {
    let days = UptimeHelper.days([], now: noon, calendar: calendar)
    #expect(days.count == 7)
    #expect(days.first?.day ?? noon < days.last?.day ?? noon)
  }

  @Test func outageIsSplitAcrossMidnight() {
    let events = [event(.offline, -3_600), event(.online, 7_200 + 43_200)]
    let days = UptimeHelper.days(events, now: noon.addingTimeInterval(86_400), calendar: calendar)
    #expect(days[5].seconds == 13 * 3_600)
    #expect(days[6].seconds == 2 * 3_600)
  }

  @Test func uptimeIsOneWithoutOutagesAndDropsWithThem() {
    let clean = UptimeHelper.days([], now: noon, calendar: calendar)
    #expect(UptimeHelper.uptime(clean, now: noon) == 1)
    let down = UptimeHelper.days([event(.offline, -3_600), event(.online, 0)], now: noon, calendar: calendar)
    #expect(UptimeHelper.uptime(down, now: noon) < 1)
  }
}
