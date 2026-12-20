import Foundation
import Network

/// Mac side: advertises over Bonjour and pushes sealed messages to every paired listener.
public actor SignalSender {
  public static let serviceType = "_blink._tcp"

  private let codec: SignalCodec
  private var listener: NWListener?
  private var connections: [NWConnection] = []
  private var sequence = 0
  private var heartbeat: Task<Void, Never>?

  public init(pairingCode: String) {
    codec = SignalCodec(pairingCode: pairingCode)
  }

  /// Returns the listening port once the listener is ready.
  public func start(advertise: Bool = true) async throws -> UInt16 {
    let listener = try NWListener(using: .tcp)
    if advertise { listener.service = NWListener.Service(type: Self.serviceType) }
    listener.newConnectionHandler = { connection in
      Task { await self.accept(connection) }
    }
    self.listener = listener
    let result = await withCheckedContinuation { (continuation: CheckedContinuation<Result<UInt16, Error>, Never>) in
      let once = OneShot<Result<UInt16, Error>>(continuation) {}
      listener.stateUpdateHandler = { state in
        switch state {
        case .ready: once.finish(.success(listener.port?.rawValue ?? 0))
        case .failed(let error): once.finish(.failure(error))
        default: break
        }
      }
      listener.start(queue: .global(qos: .utility))
    }
    return try result.get()
  }

  public func startHeartbeats(every interval: Duration = .seconds(5)) {
    heartbeat?.cancel()
    heartbeat = Task {
      while !Task.isCancelled {
        await send(.heartbeat)
        try? await Task.sleep(for: interval)
      }
    }
  }

  public func send(_ kind: SignalKind) {
    sequence += 1
    guard let sealed = try? codec.seal(SignalMessage(kind: kind, sentAt: .now, sequence: sequence)) else { return }
    let framed = SignalFraming.frame(sealed)
    for connection in connections { connection.send(content: framed, completion: .contentProcessed { _ in }) }
  }

  public func stop() {
    heartbeat?.cancel()
    listener?.cancel()
    connections.forEach { $0.cancel() }
    connections = []
  }

  private func accept(_ connection: NWConnection) {
    connection.stateUpdateHandler = { state in
      switch state {
      case .failed, .cancelled: Task { await self.drop(connection) }
      default: break
      }
    }
    connection.start(queue: .global(qos: .utility))
    connections.append(connection)
  }

  private func drop(_ connection: NWConnection) {
    connections.removeAll { $0 === connection }
  }
}
