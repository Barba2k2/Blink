import Foundation

public enum DetectionEvent: Sendable, Equatable {
  case wentOffline(since: Date)
  case recovered(Outage)

  public var isRecovery: Bool {
    if case .recovered = self { true } else { false }
  }
}
