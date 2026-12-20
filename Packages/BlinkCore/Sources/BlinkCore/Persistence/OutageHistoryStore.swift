import Foundation
import SwiftData

@MainActor
public final class OutageHistoryStore {
  public let database: BlinkDatabase

  public init(inMemory: Bool = false) throws {
    database = try BlinkDatabase(inMemory: inMemory)
  }

  public func save(_ outage: Outage) throws {
    database.container.mainContext.insert(OutageRecord(outage: outage))
    try database.container.mainContext.save()
  }

  /// Newest outage first.
  public func fetchAll() throws -> [Outage] {
    let descriptor = FetchDescriptor<OutageRecord>(sortBy: [SortDescriptor(\.startedAt, order: .reverse)])
    return try database.container.mainContext.fetch(descriptor).map(\.outage)
  }

  /// Inserts the span, or updates it when its id is already stored.
  public func saveSpan(_ span: ObservationSpan) throws {
    let id = span.id
    let descriptor = FetchDescriptor<ObservationSpanRecord>(predicate: #Predicate { $0.id == id })
    if let existing = try database.container.mainContext.fetch(descriptor).first {
      existing.endedAt = span.endedAt
    } else {
      database.container.mainContext.insert(ObservationSpanRecord(span: span))
    }
    try database.container.mainContext.save()
  }

  public func fetchSpans(since date: Date) throws -> [ObservationSpan] {
    let descriptor = FetchDescriptor<ObservationSpanRecord>(
      predicate: #Predicate { $0.endedAt >= date },
      sortBy: [SortDescriptor(\.startedAt)]
    )
    return try database.container.mainContext.fetch(descriptor).map(\.span)
  }
}
