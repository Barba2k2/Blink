import Foundation
import Network
import Testing

@testable import BlinkCore

@Suite @MainActor struct SignalChannelLoopbackTests {
  private func waitUntil(_ condition: () -> Bool) async {
    for _ in 0..<100 where !condition() { try? await Task.sleep(for: .milliseconds(50)) }
  }

  @Test func receiverGetsSealedMessagesFromSender() async throws {
    let sender = SignalSender(pairingCode: "12345678")
    let port = try await sender.start(advertise: false)
    let receiver = SignalReceiver(pairingCode: "12345678")
    receiver.connect(to: .hostPort(host: "127.0.0.1", port: NWEndpoint.Port(rawValue: port) ?? 1))
    await waitUntil { receiver.isConnected }
    try await Task.sleep(for: .milliseconds(200))
    await sender.send(.offline)
    await waitUntil { receiver.lastMessage != nil }
    #expect(receiver.lastMessage?.kind == .offline)
    #expect(receiver.state() == .receiving)
    receiver.stop()
    await sender.stop()
  }

  @Test func receiverWithWrongCodeIgnoresMessages() async throws {
    let sender = SignalSender(pairingCode: "12345678")
    let port = try await sender.start(advertise: false)
    let receiver = SignalReceiver(pairingCode: "00000000")
    receiver.connect(to: .hostPort(host: "127.0.0.1", port: NWEndpoint.Port(rawValue: port) ?? 1))
    await waitUntil { receiver.isConnected }
    try await Task.sleep(for: .milliseconds(200))
    await sender.send(.online)
    try await Task.sleep(for: .milliseconds(500))
    #expect(receiver.lastMessage == nil)
    #expect(receiver.state() == .waiting)
    receiver.stop()
    await sender.stop()
  }
}
