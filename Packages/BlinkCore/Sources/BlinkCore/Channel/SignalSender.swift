import Foundation
import Network

/// Mac side: advertises over Bonjour and pushes sealed messages to every paired listener.
public actor SignalSender {
  public static let serviceType = "_blink._tcp"

  private let codec: SignalCodec
  private var listener: NWListener?
  /// Each connection only gets messages once it has sent its nonce.
  private var connections: [ObjectIdentifier: PairedConnection] = [:]
  private var sequence = 0
  /// What heartbeats repeat, so a receiver that connects mid-outage learns the real state.
  private var state: SignalKind = .online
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
        await send(state)
        try? await Task.sleep(for: interval)
      }
    }
  }

  public func setState(_ kind: SignalKind) {
    state = kind
  }

  public func send(_ kind: SignalKind) {
    if kind != .heartbeat { state = kind }
    sequence += 1
    for paired in connections.values {
      guard let nonce = paired.nonce,
        let sealed = try? codec.seal(SignalMessage(kind: kind, sentAt: .now, sequence: sequence, nonce: nonce))
      else { continue }
      paired.connection.send(content: SignalFraming.frame(sealed), completion: .contentProcessed { _ in })
    }
  }

  public func stop() {
    heartbeat?.cancel()
    listener?.cancel()
    connections.values.forEach { $0.connection.cancel() }
    connections = [:]
  }

  private func accept(_ connection: NWConnection) {
    connection.stateUpdateHandler = { state in
      switch state {
      case .failed, .cancelled: Task { await self.drop(connection) }
      default: break
      }
    }
    connection.start(queue: .global(qos: .utility))
    let challenge = SignalNonceHelper.generate()
    connections[ObjectIdentifier(connection)] = PairedConnection(
      connection: connection, challenge: challenge, nonce: nil, framing: SignalFraming()
    )
    connection.send(content: SignalFraming.frame(challenge), completion: .contentProcessed { _ in })
    read(connection)
  }

  /// The first frame a receiver sends is its nonce plus proof of the pairing code over the sender's challenge; others are dropped.
  private func read(_ connection: NWConnection) {
    connection.receive(minimumIncompleteLength: 1, maximumLength: SignalFraming.maxPayload) { data, _, isComplete, error in
      Task {
        if let data { await self.consume(data, from: connection) }
        if error == nil, !isComplete { await self.read(connection) } else { await self.drop(connection) }
      }
    }
  }

  private func consume(_ data: Data, from connection: NWConnection) {
    let key = ObjectIdentifier(connection)
    guard var paired = connections[key] else { return }
    guard let payloads = paired.framing.append(data) else {
      drop(connection)
      return
    }
    if paired.nonce == nil, let first = payloads.first {
      guard let nonce = codec.nonce(fromHello: first, challenge: paired.challenge) else {
        drop(connection)
        return
      }
      paired.nonce = nonce
    }
    connections[key] = paired
  }

  private func drop(_ connection: NWConnection) {
    connections[ObjectIdentifier(connection)] = nil
    connection.cancel()
  }
}
