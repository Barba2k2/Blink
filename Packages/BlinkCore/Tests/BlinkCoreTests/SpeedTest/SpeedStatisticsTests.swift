import Foundation
import Testing
@testable import BlinkCore

@Suite struct SpeedStatisticsTests {
  private let now = Date(timeIntervalSince1970: 100 * 86_400)

  private func result(daysAgo: Double, download: Double) -> SpeedTestResult {
    SpeedTestResult(
      date: now.addingTimeInterval(-daysAgo * 86_400), downloadMbps: download, uploadMbps: download / 2,
      idleLatencyMs: 10, loadedLatencyMs: 30, trigger: .manual, viaVPN: false
    )
  }

  @Test func averagesOnlyTheWindow() throws {
    let results = [result(daysAgo: 1, download: 100), result(daysAgo: 3, download: 200), result(daysAgo: 20, download: 900)]
    let week = try #require(SpeedStatistics.averages(of: results, lastDays: 7, now: now))
    #expect(week.downloadMbps == 150)
    #expect(week.uploadMbps == 75)
    #expect(week.count == 2)
    let month = try #require(SpeedStatistics.averages(of: results, lastDays: 30, now: now))
    #expect(month.count == 3)
  }

  @Test func emptyWindowHasNoAverages() {
    #expect(SpeedStatistics.averages(of: [result(daysAgo: 40, download: 10)], lastDays: 30, now: now) == nil)
  }
}
