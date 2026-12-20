import Foundation
import Testing

@testable import BlinkCore

@Suite @MainActor struct SignalReplayTests {
  @Test func repeatedOrOlderSequenceIsRejected() {
    let receiver = SignalReceiver(pairingCode: "12345678")
    let now = Date.now
    #expect(receiver.accept(SignalMessage(kind: .offline, sentAt: now, sequence: 5)))
    #expect(!receiver.accept(SignalMessage(kind: .online, sentAt: now, sequence: 5)))
    #expect(!receiver.accept(SignalMessage(kind: .online, sentAt: now, sequence: 4)))
    #expect(receiver.lastMessage?.kind == .offline)
    #expect(receiver.accept(SignalMessage(kind: .online, sentAt: now, sequence: 6)))
  }
}
