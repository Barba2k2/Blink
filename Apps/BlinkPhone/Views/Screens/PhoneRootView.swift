import BlinkCore
import SwiftUI

struct PhoneRootView: View {
  @State private var code = KeychainStore(service: "app.blink.pairing").read("pairingCode")

  var body: some View {
    if let code {
      PhoneTabsView(pairingCode: code) {
        try? KeychainStore(service: "app.blink.pairing").write(nil, for: "pairingCode")
        self.code = nil
      }
    } else {
      PairingEntryView { entered in
        try? KeychainStore(service: "app.blink.pairing").write(entered, for: "pairingCode")
        code = entered
      }
    }
  }
}
