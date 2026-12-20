import BlinkCore
import SwiftUI

struct MacStatusView: View {
  let onUnpair: () -> Void
  @State private var receiver: SignalReceiver
  private let alerts = PhoneAlertService()

  init(pairingCode: String, onUnpair: @escaping () -> Void) {
    self.onUnpair = onUnpair
    _receiver = State(initialValue: SignalReceiver(pairingCode: pairingCode))
  }

  var body: some View {
    TimelineView(.periodic(from: .now, by: 1)) { timeline in
      let display = MacStatusDisplayHelper.display(state: receiver.state(now: timeline.date), lastKind: receiver.lastMessage?.kind)
      VStack(spacing: 12) {
        Image(systemName: display.symbol)
          .font(.system(size: 56))
        Text(display.title)
          .font(.title2.bold())
        Text(display.detail)
          .foregroundStyle(.secondary)
          .multilineTextAlignment(.center)
        Button("Unpair", action: onUnpair)
          .padding(.top, 24)
      }
      .padding()
      .onChange(of: display) { _, new in
        if new.symbol != MacStatusDisplayHelper.waitingSymbol { alerts.post(new) }
      }
    }
    .task { await alerts.requestAuthorization() }
    .onAppear { receiver.browse() }
    .onDisappear { receiver.stop() }
  }
}
