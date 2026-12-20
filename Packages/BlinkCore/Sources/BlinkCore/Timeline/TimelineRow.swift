import Foundation

public struct TimelineRow: Sendable, Equatable, Identifiable {
  public let event: StatusEvent
  /// For an offline event: how long it lasted. Nil while ongoing and for other kinds.
  public let duration: TimeInterval?
  public let isOngoing: Bool

  public var id: UUID { event.id }
}
