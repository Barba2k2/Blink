import Foundation
import Testing

@testable import BlinkCore

@Suite struct SignalCodecTests {
  private let now = Date(timeIntervalSince1970: 1_800_000_000)

  @Test func roundTrips() throws {
    let codec = SignalCodec(pairingCode: "12345678")
    let message = SignalMessage(kind: .offline, sentAt: now, sequence: 7)
    #expect(try codec.open(codec.seal(message), now: now) == message)
  }

  @Test func wrongCodeIsRejected() throws {
    let sealed = try SignalCodec(pairingCode: "12345678").seal(SignalMessage(kind: .online, sentAt: now, sequence: 1))
    #expect(throws: SignalCodecError.invalid) { try SignalCodec(pairingCode: "87654321").open(sealed, now: now) }
  }

  @Test func tamperedDataIsRejected() throws {
    let codec = SignalCodec(pairingCode: "12345678")
    var sealed = try codec.seal(SignalMessage(kind: .heartbeat, sentAt: now, sequence: 1))
    sealed[sealed.count - 1] ^= 0xFF
    #expect(throws: SignalCodecError.invalid) { try codec.open(sealed, now: now) }
  }

  @Test func oldMessagesAreRejected() throws {
    let codec = SignalCodec(pairingCode: "12345678")
    let sealed = try codec.seal(SignalMessage(kind: .heartbeat, sentAt: now, sequence: 1))
    #expect(throws: SignalCodecError.tooOld) { try codec.open(sealed, now: now.addingTimeInterval(31)) }
  }
}
