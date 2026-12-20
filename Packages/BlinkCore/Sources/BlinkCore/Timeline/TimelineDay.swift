import Foundation

public struct TimelineDay: Sendable, Equatable, Identifiable {
  public let day: Date
  public let rows: [TimelineRow]

  public var id: Date { day }
}
