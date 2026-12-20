import Foundation

public struct ProbeResult: Sendable, Equatable {
  public let target: URL
  public let succeeded: Bool
  public let finishedAt: Date

  public init(target: URL, succeeded: Bool, finishedAt: Date) {
    self.target = target
    self.succeeded = succeeded
    self.finishedAt = finishedAt
  }
}
