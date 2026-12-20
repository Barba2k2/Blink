import Foundation

public struct SignalMessage: Codable, Sendable, Equatable {
  public let kind: SignalKind
  public let sentAt: Date
  public let sequence: Int

  public init(kind: SignalKind, sentAt: Date, sequence: Int) {
    self.kind = kind
    self.sentAt = sentAt
    self.sequence = sequence
  }
}
