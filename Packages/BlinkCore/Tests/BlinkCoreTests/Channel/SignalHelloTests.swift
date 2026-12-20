import Foundation
import Testing

@testable import BlinkCore

@Suite struct SignalHelloTests {
  private let challenge = SignalNonceHelper.generate()

  @Test func helloWithSameCodeYieldsTheNonce() {
    let nonce = SignalNonceHelper.generate()
    let hello = SignalCodec(pairingCode: "12345678").hello(challenge: challenge, nonce: nonce)
    #expect(SignalCodec(pairingCode: "12345678").nonce(fromHello: hello, challenge: challenge) == nonce)
  }

  @Test func helloWithWrongCodeOrGarbageIsRefused() {
    let hello = SignalCodec(pairingCode: "00000000").hello(challenge: challenge, nonce: SignalNonceHelper.generate())
    let codec = SignalCodec(pairingCode: "12345678")
    #expect(codec.nonce(fromHello: hello, challenge: challenge) == nil)
    #expect(codec.nonce(fromHello: Data([1, 2, 3]), challenge: challenge) == nil)
  }

  @Test func helloAnsweringAnotherChallengeIsRefused() {
    let codec = SignalCodec(pairingCode: "12345678")
    let hello = codec.hello(challenge: SignalNonceHelper.generate(), nonce: SignalNonceHelper.generate())
    #expect(codec.nonce(fromHello: hello, challenge: challenge) == nil)
  }
}
