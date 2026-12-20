import CryptoKit
import Foundation

/// Messages are AES-GCM sealed with a key derived from the pairing code, and rejected when
/// older than `maxAge`, which limits replays. With a short code the key is only as strong
/// as the code: pair on a trusted network.
public struct SignalCodec: Sendable {
  private let key: SymmetricKey
  private let maxAge: TimeInterval

  public init(pairingCode: String, maxAge: TimeInterval = 30) {
    key = HKDF<SHA256>.deriveKey(
      inputKeyMaterial: SymmetricKey(data: Data(pairingCode.utf8)),
      salt: Data("blink.pairing.v1".utf8),
      info: Data("signal".utf8),
      outputByteCount: 32
    )
    self.maxAge = maxAge
  }

  public func seal(_ message: SignalMessage) throws -> Data {
    let plain = try JSONEncoder().encode(message)
    guard let combined = try AES.GCM.seal(plain, using: key).combined else { throw SignalCodecError.invalid }
    return combined
  }

  public func open(_ data: Data, now: Date = .now) throws -> SignalMessage {
    guard let box = try? AES.GCM.SealedBox(combined: data), let plain = try? AES.GCM.open(box, using: key),
      let message = try? JSONDecoder().decode(SignalMessage.self, from: plain)
    else { throw SignalCodecError.invalid }
    guard abs(now.timeIntervalSince(message.sentAt)) <= maxAge else { throw SignalCodecError.tooOld }
    return message
  }
}
