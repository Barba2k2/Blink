import Foundation
import Testing
@testable import BlinkCore

@Suite struct ObservationTrackerTests {
  private let origin = Date(timeIntervalSince1970: 0)

  @Test func closeChecksExtendTheSameSpan() {
    var tracker = ObservationTracker(maxGap: 40)
    let first = tracker.record(at: origin)
    let second = tracker.record(at: origin.addingTimeInterval(15))
    #expect(first.id == second.id)
    #expect(second.endedAt == origin.addingTimeInterval(15))
  }

  @Test func longGapStartsNewSpan() {
    var tracker = ObservationTracker(maxGap: 40)
    let first = tracker.record(at: origin)
    let second = tracker.record(at: origin.addingTimeInterval(600))
    #expect(first.id != second.id)
    #expect(second.startedAt == origin.addingTimeInterval(600))
  }
}
