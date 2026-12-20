import Foundation
import Network
import Observation

/// iPhone side: finds the Mac over Bonjour, reads sealed messages and tracks silence.
/// A peer only counts once it sends a message sealed with the pairing key; others are dropped
/// and skipped, so a stranger advertising the same service cannot block the real Mac.
@MainActor
@Observable
public final class SignalReceiver {
  public private(set) var lastMessage: SignalMessage?
  public private(set) var watchdog = SilenceWatchdog()
  public private(set) var isConnected = false

  @ObservationIgnored private let codec: SignalCodec
  @ObservationIgnored private let handshakeTimeout: Duration
  @ObservationIgnored private var browser: NWBrowser?
  @ObservationIgnored private var connection: NWConnection?
  @ObservationIgnored private var candidates: [NWEndpoint] = []
  @ObservationIgnored private var rejected: Set<NWEndpoint> = []
  @ObservationIgnored private var framing = SignalFraming()
  @ObservationIgnored private var lastSequence = 0
  @ObservationIgnored private var answeredChallenge = false
  @ObservationIgnored var connectionNonce = SignalNonceHelper.generate()
  @ObservationIgnored private var handshake: Task<Void, Never>?
  @ObservationIgnored private var retry: Task<Void, Never>?

  public init(pairingCode: String, watchdog: SilenceWatchdog = SilenceWatchdog(), handshakeTimeout: Duration = .seconds(10)) {
    codec = SignalCodec(pairingCode: pairingCode)
    self.handshakeTimeout = handshakeTimeout
    self.watchdog = watchdog
  }

  public func state(now: Date = .now) -> SilenceWatchdog.State {
    watchdog.state(now: now)
  }

  public func browse() {
    browser?.cancel()
    rejected = []
    let browser = NWBrowser(for: .bonjour(type: SignalSender.serviceType, domain: nil), using: .tcp)
    browser.browseResultsChangedHandler = { results, _ in
      let endpoints = results.map(\.endpoint)
      Task { @MainActor in
        self.candidates = endpoints
        self.connectToNextCandidate()
      }
    }
    browser.start(queue: .global(qos: .utility))
    self.browser = browser
  }

  public func connect(to endpoint: NWEndpoint) {
    guard connection == nil else { return }
    let connection = NWConnection(to: endpoint, using: .tcp)
    connection.stateUpdateHandler = { state in
      Task { @MainActor in self.handle(state, of: connection, endpoint: endpoint) }
    }
    self.connection = connection
    framing = SignalFraming()
    lastSequence = 0
    answeredChallenge = false
    connectionNonce = SignalNonceHelper.generate()
    connection.start(queue: .global(qos: .utility))
  }

  public func stop() {
    browser?.cancel()
    handshake?.cancel()
    retry?.cancel()
    connection?.cancel()
    connection = nil
    isConnected = false
  }

  /// Accepts a message only if it carries this connection's nonce, so a captured message
  /// replayed on another connection fails, and its sequence is newer than the last one.
  func accept(_ message: SignalMessage) -> Bool {
    guard message.nonce == connectionNonce, message.sequence > lastSequence else { return false }
    lastSequence = message.sequence
    lastMessage = message
    watchdog.received(at: .now)
    return true
  }

  private func connectToNextCandidate() {
    guard connection == nil, let next = candidates.first(where: { !rejected.contains($0) }) else { return }
    connect(to: next)
  }

  private func handle(_ state: NWConnection.State, of connection: NWConnection, endpoint: NWEndpoint) {
    switch state {
    case .ready:
      isConnected = true
      read(connection)
      startHandshake(for: connection, endpoint: endpoint)
    case .failed, .cancelled:
      guard self.connection === connection else { return }
      self.connection = nil
      isConnected = false
      handshake?.cancel()
      scheduleRetry()
    default: break
    }
  }

  /// A real Mac sends a heartbeat every few seconds; silence right after connecting means a stranger.
  private func startHandshake(for connection: NWConnection, endpoint: NWEndpoint) {
    handshake?.cancel()
    handshake = Task {
      try? await Task.sleep(for: handshakeTimeout)
      guard !Task.isCancelled, self.connection === connection, lastSequence == 0 else { return }
      reject(connection, endpoint: endpoint)
    }
  }

  private func reject(_ connection: NWConnection, endpoint: NWEndpoint) {
    rejected.insert(endpoint)
    connection.cancel()
  }

  private func scheduleRetry() {
    retry?.cancel()
    retry = Task {
      try? await Task.sleep(for: .seconds(3))
      guard !Task.isCancelled else { return }
      connectToNextCandidate()
    }
  }

  private func read(_ connection: NWConnection) {
    connection.receive(minimumIncompleteLength: 1, maximumLength: SignalFraming.maxPayload) { data, _, isComplete, error in
      Task { @MainActor in
        if let data, let endpoint = connection.endpoint as NWEndpoint? { self.consume(data, from: connection, endpoint: endpoint) }
        if error == nil, !isComplete, self.connection === connection { self.read(connection) } else { connection.cancel() }
      }
    }
  }

  private func consume(_ data: Data, from connection: NWConnection, endpoint: NWEndpoint) {
    guard let payloads = framing.append(data) else {
      reject(connection, endpoint: endpoint)
      return
    }
    for payload in payloads {
      if !answeredChallenge {
        answeredChallenge = true
        let hello = codec.hello(challenge: payload, nonce: connectionNonce)
        connection.send(content: SignalFraming.frame(hello), completion: .contentProcessed { _ in })
        continue
      }
      guard let message = try? codec.open(payload) else {
        reject(connection, endpoint: endpoint)
        return
      }
      if !accept(message) {
        reject(connection, endpoint: endpoint)
        return
      }
    }
  }
}
