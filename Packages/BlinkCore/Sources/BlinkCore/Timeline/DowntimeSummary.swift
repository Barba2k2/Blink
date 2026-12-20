import Foundation

public struct DowntimeSummary: Sendable, Equatable {
  public let outageCount: Int
  public let totalSeconds: TimeInterval
  public let lastOutage: DateInterval?
}
