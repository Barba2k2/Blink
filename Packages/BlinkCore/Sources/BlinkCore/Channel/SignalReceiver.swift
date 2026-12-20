import Foundation
import Network
import Observation

/// iPhone side: finds the Mac over Bonjour, reads sealed messages and tracks silence.
@MainActor
@Observable
public final class SignalReceiver {
  public private(set) var lastMessage: SignalMessage?
  public private(set) var watchdog = SilenceWatchdog()
  public private(set) var isConnected = false

  @ObservationIgnored private let codec: SignalCodec
  @ObservationIgnored private var browser: NWBrowser?
  @ObservationIgnored private var connection: NWConnection?
  @ObservationIgnored private var framing = SignalFraming()

  public init(pairingCode: String, watchdog: SilenceWatchdog = SilenceWatchdog()) {
    codec = SignalCodec(pairingCode: pairingCode)
    self.watchdog = watchdog
  }

  public func state(now: Date = .now) -> SilenceWatchdog.State {
    watchdog.state(now: now)
  }

  public func browse() {
    browser?.cancel()
    let browser = NWBrowser(for: .bonjour(type: SignalSender.serviceType, domain: nil), using: .tcp)
    browser.browseResultsChangedHandler = { results, _ in
      guard let endpoint = results.first?.endpoint else { return }
      Task { @MainActor in self.connect(to: endpoint) }
    }
    browser.start(queue: .global(qos: .utility))
    self.browser = browser
  }

  public func connect(to endpoint: NWEndpoint) {
    guard connection == nil else { return }
    let connection = NWConnection(to: endpoint, using: .tcp)
    connection.stateUpdateHandler = { state in
      Task { @MainActor in self.handle(state, of: connection) }
    }
    self.connection = connection
    framing = SignalFraming()
    connection.start(queue: .global(qos: .utility))
  }

  public func stop() {
    browser?.cancel()
    connection?.cancel()
    connection = nil
    isConnected = false
  }

  private func handle(_ state: NWConnection.State, of connection: NWConnection) {
    switch state {
    case .ready:
      isConnected = true
      read(connection)
    case .failed, .cancelled:
      if self.connection === connection { self.connection = nil }
      isConnected = false
    default: break
    }
  }

  private func read(_ connection: NWConnection) {
    connection.receive(minimumIncompleteLength: 1, maximumLength: SignalFraming.maxPayload) { data, _, isComplete, error in
      Task { @MainActor in
        if let data { self.consume(data, from: connection) }
        if error == nil, !isComplete, self.connection === connection { self.read(connection) } else { connection.cancel() }
      }
    }
  }

  private func consume(_ data: Data, from connection: NWConnection) {
    guard let payloads = framing.append(data) else {
      connection.cancel()
      return
    }
    for payload in payloads {
      guard let message = try? codec.open(payload) else { continue }
      lastMessage = message
      watchdog.received(at: .now)
    }
  }
}
