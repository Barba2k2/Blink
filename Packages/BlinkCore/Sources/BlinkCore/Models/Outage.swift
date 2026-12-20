import Foundation

public struct Outage: Sendable, Equatable, Identifiable {
  public let id: UUID
  public let startedAt: Date
  public let endedAt: Date

  public var duration: TimeInterval { endedAt.timeIntervalSince(startedAt) }
  public var interval: DateInterval { DateInterval(start: startedAt, end: max(startedAt, endedAt)) }

  public init(id: UUID = UUID(), startedAt: Date, endedAt: Date) {
    self.id = id
    self.startedAt = startedAt
    self.endedAt = endedAt
  }
}
