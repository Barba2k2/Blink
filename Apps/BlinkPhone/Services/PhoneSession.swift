import BlinkCore
import Observation
import SwiftUI

/// Owns the link to the paired Mac: follows its state, records changes and raises alerts.
@MainActor
@Observable
final class PhoneSession {
  let receiver: SignalReceiver
  let events: StatusEventStore
  var alertsEnabled = true
  private(set) var link: MacLinkState = .searching
  private(set) var since: Date?
  @ObservationIgnored private let alerts = PhoneAlertService()
  @ObservationIgnored private var loop: Task<Void, Never>?

  init(pairingCode: String, events: StatusEventStore = StatusEventStore()) {
    receiver = SignalReceiver(pairingCode: pairingCode)
    self.events = events
  }

  func start() {
    if events.events.last?.kind == .offline { events.append(StatusEvent(kind: .lost, date: .now)) }
    receiver.browse()
    Task { await alerts.requestAuthorization() }
    loop?.cancel()
    loop = Task { [weak self] in
      while !Task.isCancelled {
        self?.refresh(now: .now)
        try? await Task.sleep(for: .seconds(1))
      }
    }
  }

  func stop() {
    loop?.cancel()
    receiver.stop()
  }

  private func refresh(now: Date) {
    let new = MacLinkStateHelper.state(watchdog: receiver.state(now: now), lastKind: receiver.lastMessage?.kind)
    guard new != link else { return }
    if let event = StatusEventHelper.event(from: link, to: new, at: now) {
      events.append(event)
      if alertsEnabled, event.kind != .connected { alerts.post(LinkAppearanceHelper.appearance(for: new)) }
    }
    link = new
    since = now
  }
}
