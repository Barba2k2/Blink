import Foundation
import Network
import Testing

@testable import BlinkCore

@Suite @MainActor struct SignalSpoofTests {
  @Test func silentServerIsDroppedAfterHandshakeTimeout() async throws {
    let listener = try NWListener(using: .tcp)
    let accepted = Counter()
    listener.newConnectionHandler = { connection in
      accepted.increment()
      connection.start(queue: .global())
    }
    let port = try await ready(listener)
    let receiver = SignalReceiver(pairingCode: "12345678", handshakeTimeout: .milliseconds(300))
    receiver.connect(to: .hostPort(host: "127.0.0.1", port: NWEndpoint.Port(rawValue: port) ?? 1))
    for _ in 0..<40 where !receiver.isConnected { try await Task.sleep(for: .milliseconds(50)) }
    #expect(receiver.isConnected)
    for _ in 0..<40 where receiver.isConnected { try await Task.sleep(for: .milliseconds(50)) }
    #expect(!receiver.isConnected)
    #expect(receiver.lastMessage == nil)
    receiver.stop()
    listener.cancel()
  }

  private func ready(_ listener: NWListener) async throws -> UInt16 {
    try await withCheckedThrowingContinuation { continuation in
      let once = Counter()
      listener.stateUpdateHandler = { state in
        switch state {
        case .ready where once.increment() == 1: continuation.resume(returning: listener.port?.rawValue ?? 0)
        case .failed(let error) where once.increment() == 1: continuation.resume(throwing: error)
        default: break
        }
      }
      listener.start(queue: .global())
    }
  }
}

private final class Counter: @unchecked Sendable {
  private let lock = NSLock()
  private var value = 0

  @discardableResult
  func increment() -> Int {
    lock.lock()
    defer { lock.unlock() }
    value += 1
    return value
  }
}
