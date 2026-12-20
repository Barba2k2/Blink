import Foundation

/// A stretch of time during which the monitor was actually measuring.
public struct ObservationSpan: Sendable, Equatable, Identifiable {
  public let id: UUID
  public let startedAt: Date
  public var endedAt: Date

  public var interval: DateInterval { DateInterval(start: startedAt, end: max(startedAt, endedAt)) }

  public init(id: UUID = UUID(), startedAt: Date, endedAt: Date) {
    self.id = id
    self.startedAt = startedAt
    self.endedAt = endedAt
  }
}
