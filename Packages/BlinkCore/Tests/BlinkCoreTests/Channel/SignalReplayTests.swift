import Foundation
import Testing

@testable import BlinkCore

@Suite @MainActor struct SignalReplayTests {
  @Test func repeatedOrOlderSequenceIsRejected() {
    let receiver = SignalReceiver(pairingCode: "12345678")
    let now = Date.now
    let nonce = receiver.connectionNonce
    #expect(receiver.accept(SignalMessage(kind: .offline, sentAt: now, sequence: 5, nonce: nonce)))
    #expect(!receiver.accept(SignalMessage(kind: .online, sentAt: now, sequence: 5, nonce: nonce)))
    #expect(!receiver.accept(SignalMessage(kind: .online, sentAt: now, sequence: 4, nonce: nonce)))
    #expect(receiver.lastMessage?.kind == .offline)
    #expect(receiver.accept(SignalMessage(kind: .online, sentAt: now, sequence: 6, nonce: nonce)))
  }

  @Test func messageFromAnotherConnectionIsRejected() {
    let receiver = SignalReceiver(pairingCode: "12345678")
    let stranger = SignalMessage(kind: .offline, sentAt: .now, sequence: 1, nonce: SignalNonceHelper.generate())
    #expect(!receiver.accept(stranger))
    #expect(receiver.lastMessage == nil)
  }
}
