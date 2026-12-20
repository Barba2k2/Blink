import CommonCrypto
import CryptoKit
import Foundation

/// Messages are AES-GCM sealed with a key derived from the pairing code, and rejected when
/// older than `maxAge`, which limits replays. The short code still caps the key's strength:
/// the slow KDF raises the cost of guessing it, it does not remove the risk. Pair on a trusted network.
public struct SignalCodec: Sendable {
  private let key: SymmetricKey
  private let maxAge: TimeInterval

  public init(pairingCode: String, maxAge: TimeInterval = 30) {
    key = Self.deriveKey(pairingCode)
    self.maxAge = maxAge
  }

  /// PBKDF2 with a high iteration count makes each guess of the short code expensive for
  /// an attacker who captured a message. The salt is fixed because the code is all the peers share.
  private static func deriveKey(_ code: String) -> SymmetricKey {
    let salt = Array("blink.pairing.v1".utf8)
    var derived = [UInt8](repeating: 0, count: 32)
    let password = Array(code.utf8).map { Int8(bitPattern: $0) }
    CCKeyDerivationPBKDF(
      CCPBKDFAlgorithm(kCCPBKDF2), password, password.count, salt, salt.count,
      CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256), 600_000, &derived, derived.count
    )
    return SymmetricKey(data: derived)
  }

  /// Proof that a peer knows the pairing code, bound to the sender's fresh challenge so a
  /// captured hello cannot be replayed on another connection.
  public func hello(challenge: Data, nonce: Data) -> Data {
    nonce + Data(HMAC<SHA256>.authenticationCode(for: challenge + nonce, using: key))
  }

  /// Returns the nonce when `hello` answers `challenge` with the same pairing code.
  public func nonce(fromHello hello: Data, challenge: Data) -> Data? {
    let nonceLength = SignalNonceHelper.length
    guard hello.count == nonceLength + SHA256.byteCount else { return nil }
    let nonce = Data(hello.prefix(nonceLength))
    let valid = HMAC<SHA256>.isValidAuthenticationCode(hello.dropFirst(nonceLength), authenticating: challenge + nonce, using: key)
    return valid ? nonce : nil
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
