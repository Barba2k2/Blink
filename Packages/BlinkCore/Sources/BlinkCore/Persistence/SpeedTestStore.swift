import Foundation
import SwiftData

@MainActor
public final class SpeedTestStore {
  private let database: BlinkDatabase
  private let keepLast: Int

  public init(database: BlinkDatabase, keepLast: Int = 500) {
    self.database = database
    self.keepLast = keepLast
  }

  public func save(_ result: SpeedTestResult) throws {
    let context = database.container.mainContext
    context.insert(SpeedTestRecord(result: result))
    try context.save()
    try prune()
  }

  /// Newest test first.
  public func fetchAll() throws -> [SpeedTestResult] {
    let descriptor = FetchDescriptor<SpeedTestRecord>(sortBy: [SortDescriptor(\.date, order: .reverse)])
    return try database.container.mainContext.fetch(descriptor).map(\.result)
  }

  private func prune() throws {
    let context = database.container.mainContext
    var descriptor = FetchDescriptor<SpeedTestRecord>(sortBy: [SortDescriptor(\.date, order: .reverse)])
    descriptor.fetchOffset = keepLast
    for stale in try context.fetch(descriptor) { context.delete(stale) }
    try context.save()
  }
}
