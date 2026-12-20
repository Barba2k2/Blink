import Foundation
import Observation

/// Mac side of pairing: owns the code shown to the user and the sender it unlocks.
@MainActor
@Observable
public final class PairingService {
  public private(set) var code: String?
  public private(set) var isActive = false
  public private(set) var failed = false
  @ObservationIgnored private let secrets: SecretStoring
  @ObservationIgnored private var sender: SignalSender?

  public init(secrets: SecretStoring = KeychainStore(service: "app.blink.pairing")) {
    self.secrets = secrets
    code = secrets.read("pairingCode")
  }

  public func start() async {
    let code = self.code ?? PairingCodeHelper.generate()
    do {
      try secrets.write(code, for: "pairingCode")
      let sender = SignalSender(pairingCode: code)
      _ = try await sender.start()
      await sender.startHeartbeats()
      self.sender = sender
      self.code = code
      isActive = true
      failed = false
    } catch {
      isActive = false
      failed = true
    }
  }

  /// A new code unpairs every iPhone that knew the old one.
  public func regenerate() async {
    await sender?.stop()
    sender = nil
    code = nil
    isActive = false
    try? secrets.write(nil, for: "pairingCode")
    await start()
  }

  /// Sets what the iPhone sees until the next outage event.
  public func setStatus(_ status: ConnectionStatus) async {
    switch status {
    case .offline: await sender?.setState(.offline)
    case .online: await sender?.setState(.online)
    case .unknown: break
    }
  }

  public func notify(_ event: DetectionEvent) async {
    await sender?.send(event.isRecovery ? .online : .offline)
  }
}
