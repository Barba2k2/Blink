import Foundation
import Testing
@testable import BlinkCore

@MainActor
@Suite struct ObservationSpanStoreTests {
  @Test func savingSameSpanTwiceUpdatesInsteadOfDuplicating() throws {
    let store = try OutageHistoryStore(inMemory: true)
    var span = ObservationSpan(startedAt: Date(timeIntervalSince1970: 100), endedAt: Date(timeIntervalSince1970: 100))
    try store.saveSpan(span)
    span.endedAt = Date(timeIntervalSince1970: 160)
    try store.saveSpan(span)
    let stored = try store.fetchSpans(since: Date(timeIntervalSince1970: 0))
    #expect(stored == [span])
  }

  @Test func fetchSkipsSpansEndedBeforeCutoff() throws {
    let store = try OutageHistoryStore(inMemory: true)
    try store.saveSpan(ObservationSpan(startedAt: Date(timeIntervalSince1970: 0), endedAt: Date(timeIntervalSince1970: 50)))
    #expect(try store.fetchSpans(since: Date(timeIntervalSince1970: 100)).isEmpty)
  }
}
