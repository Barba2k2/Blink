import Foundation

/// The iPhone side: no message for `limit` seconds means the Mac is unreachable,
/// which is different from the Mac reporting that the internet is down.
public struct SilenceWatchdog: Sendable, Equatable {
  public enum State: Sendable, Equatable {
    case waiting
    case receiving
    case noCommunication
  }

  public let limit: TimeInterval
  public private(set) var lastMessageAt: Date?

  public init(limit: TimeInterval = 15) {
    self.limit = limit
  }

  public mutating func received(at date: Date) {
    lastMessageAt = date
  }

  public func state(now: Date) -> State {
    guard let last = lastMessageAt else { return .waiting }
    return now.timeIntervalSince(last) > limit ? .noCommunication : .receiving
  }
}
