import SwiftUI

struct PhoneTabsView: View {
  let onUnpair: () -> Void
  @State private var session: PhoneSession

  init(pairingCode: String, onUnpair: @escaping () -> Void) {
    self.onUnpair = onUnpair
    _session = State(initialValue: PhoneSession(pairingCode: pairingCode))
  }

  var body: some View {
    TabView {
      StatusTab(session: session).tabItem { Label("Status", systemImage: "wifi") }
      HistoryTab(session: session).tabItem { Label("History", systemImage: "clock") }
      SettingsTab(session: session, onUnpair: onUnpair).tabItem { Label("Settings", systemImage: "gearshape") }
    }
    .onAppear { session.start() }
    .onDisappear { session.stop() }
  }
}
