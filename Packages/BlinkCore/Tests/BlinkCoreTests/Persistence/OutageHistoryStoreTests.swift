import Foundation
import Testing
@testable import BlinkCore

@MainActor
@Suite struct OutageHistoryStoreTests {
  @Test func returnsNewestFirst() throws {
    let store = try OutageHistoryStore(inMemory: true)
    let older = Outage(startedAt: Date(timeIntervalSince1970: 100), endedAt: Date(timeIntervalSince1970: 130))
    let newer = Outage(startedAt: Date(timeIntervalSince1970: 500), endedAt: Date(timeIntervalSince1970: 620))
    try store.save(older)
    try store.save(newer)
    #expect(try store.fetchAll() == [newer, older])
  }

  @Test func startsEmpty() throws {
    #expect(try OutageHistoryStore(inMemory: true).fetchAll().isEmpty)
  }
}
