import Foundation

/// TCP is a byte stream: each message travels as a 4-byte big-endian length plus the payload.
public struct SignalFraming: Sendable {
  public static let maxPayload = 65_536
  private var pending = Data()

  public init() {}

  public static func frame(_ payload: Data) -> Data {
    var length = UInt32(payload.count).bigEndian
    return Data(bytes: &length, count: 4) + payload
  }

  /// Returns every complete payload; nil when the stream is corrupt and must be dropped.
  public mutating func append(_ data: Data) -> [Data]? {
    pending.append(data)
    var payloads: [Data] = []
    while pending.count >= 4 {
      let length = pending.prefix(4).reduce(0) { $0 << 8 | Int($1) }
      guard length <= Self.maxPayload else { return nil }
      guard pending.count >= 4 + length else { break }
      payloads.append(pending.dropFirst(4).prefix(length))
      pending = Data(pending.dropFirst(4 + length))
    }
    return payloads
  }
}
