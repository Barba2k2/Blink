import Foundation
import Testing
@testable import BlinkCore

@MainActor
@Suite struct SpeedTestStoreTests {
  private func result(at seconds: TimeInterval) -> SpeedTestResult {
    SpeedTestResult(
      date: Date(timeIntervalSince1970: seconds), downloadMbps: 100, uploadMbps: 50,
      idleLatencyMs: 12, loadedLatencyMs: 40, trigger: .scheduled, viaVPN: true
    )
  }

  @Test func roundTripsAllFieldsNewestFirst() throws {
    let store = SpeedTestStore(database: try BlinkDatabase(inMemory: true))
    let older = result(at: 100)
    let newer = result(at: 200)
    try store.save(older)
    try store.save(newer)
    #expect(try store.fetchAll() == [newer, older])
  }

  @Test func keepsOnlyTheNewestLimit() throws {
    let store = SpeedTestStore(database: try BlinkDatabase(inMemory: true), keepLast: 3)
    for second in 1...5 { try store.save(result(at: Double(second))) }
    let kept = try store.fetchAll().map(\.date.timeIntervalSince1970)
    #expect(kept == [5, 4, 3])
  }

  @Test func historyStoreAndSpeedStoreShareOneDatabase() throws {
    let history = try OutageHistoryStore(inMemory: true)
    let speed = SpeedTestStore(database: history.database)
    try speed.save(result(at: 1))
    try history.save(Outage(startedAt: Date(timeIntervalSince1970: 1), endedAt: Date(timeIntervalSince1970: 2)))
    #expect(try speed.fetchAll().count == 1)
    #expect(try history.fetchAll().count == 1)
  }
}
