import Foundation

public struct DailyDowntime: Sendable, Equatable, Identifiable {
  public let day: Date
  public let seconds: TimeInterval

  public var id: Date { day }
}
