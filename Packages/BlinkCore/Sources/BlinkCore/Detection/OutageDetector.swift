import Foundation

/// Confirms an outage after N consecutive rounds with no valid answer from any
/// control target; ends it when any target answers again.
public struct OutageDetector: Sendable {
  public private(set) var status: ConnectionStatus = .unknown
  private let failuresToConfirm: Int
  private var consecutiveFailures = 0
  private var firstFailureAt: Date?

  public init(failuresToConfirm: Int) {
    self.failuresToConfirm = failuresToConfirm
  }

  public mutating func record(round: [ProbeResult], at now: Date) -> DetectionEvent? {
    if round.contains(where: \.succeeded) {
      return handleSuccess(at: now)
    }
    return handleFailure(round: round, at: now)
  }

  private mutating func handleSuccess(at now: Date) -> DetectionEvent? {
    defer {
      status = .online
      consecutiveFailures = 0
      firstFailureAt = nil
    }
    if case .offline(let since) = status {
      return .recovered(Outage(startedAt: since, endedAt: now))
    }
    return nil
  }

  private mutating func handleFailure(round: [ProbeResult], at now: Date) -> DetectionEvent? {
    guard !round.isEmpty else { return nil }
    consecutiveFailures += 1
    if firstFailureAt == nil { firstFailureAt = now }
    guard consecutiveFailures >= failuresToConfirm, let start = firstFailureAt else { return nil }
    if case .offline = status { return nil }
    status = .offline(since: start)
    return .wentOffline(since: start)
  }
}
