import Foundation
import Testing
@testable import BlinkCore

@Suite struct SpeedTestScheduleTests {
  private let now = Date(timeIntervalSince1970: 1_000_000)

  @Test func manualIsNeverDue() {
    #expect(!SpeedTestSchedule.manual.isDue(lastScheduledRun: nil, now: now))
  }

  @Test func neverRunMeansDue() {
    #expect(SpeedTestSchedule.daily.isDue(lastScheduledRun: nil, now: now))
  }

  @Test func dueOnlyAfterTheInterval() {
    #expect(!SpeedTestSchedule.daily.isDue(lastScheduledRun: now.addingTimeInterval(-3_600), now: now))
    #expect(SpeedTestSchedule.daily.isDue(lastScheduledRun: now.addingTimeInterval(-86_400), now: now))
    #expect(!SpeedTestSchedule.weekly.isDue(lastScheduledRun: now.addingTimeInterval(-86_400 * 6), now: now))
    #expect(SpeedTestSchedule.monthly.isDue(lastScheduledRun: now.addingTimeInterval(-86_400 * 31), now: now))
  }
}
