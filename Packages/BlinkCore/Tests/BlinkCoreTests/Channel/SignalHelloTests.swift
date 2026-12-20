import Foundation
import Testing

@testable import BlinkCore

@Suite struct SignalHelloTests {
  @Test func helloWithSameCodeYieldsTheNonce() {
    let nonce = SignalNonceHelper.generate()
    let hello = SignalCodec(pairingCode: "12345678").hello(for: nonce)
    #expect(SignalCodec(pairingCode: "12345678").nonce(fromHello: hello) == nonce)
  }

  @Test func helloWithWrongCodeOrGarbageIsRefused() {
    let hello = SignalCodec(pairingCode: "00000000").hello(for: SignalNonceHelper.generate())
    let codec = SignalCodec(pairingCode: "12345678")
    #expect(codec.nonce(fromHello: hello) == nil)
    #expect(codec.nonce(fromHello: Data([1, 2, 3])) == nil)
  }
}
