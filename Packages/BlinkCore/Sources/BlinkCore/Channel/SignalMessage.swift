import Foundation

public struct SignalMessage: Codable, Sendable, Equatable {
  public let kind: SignalKind
  public let sentAt: Date
  public let sequence: Int
  /// Random value the receiver chose for this connection; binds the message to it.
  public let nonce: Data

  public init(kind: SignalKind, sentAt: Date, sequence: Int, nonce: Data = Data()) {
    self.kind = kind
    self.sentAt = sentAt
    self.sequence = sequence
    self.nonce = nonce
  }
}
