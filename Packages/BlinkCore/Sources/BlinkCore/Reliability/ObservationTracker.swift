import Foundation

public struct ObservationTracker: Sendable {
  private let maxGap: TimeInterval
  public private(set) var current: ObservationSpan?

  public init(maxGap: TimeInterval) {
    self.maxGap = maxGap
  }

  public mutating func record(at now: Date) -> ObservationSpan {
    if var span = current, now.timeIntervalSince(span.endedAt) <= maxGap {
      span.endedAt = now
      current = span
      return span
    }
    let span = ObservationSpan(startedAt: now, endedAt: now)
    current = span
    return span
  }
}
