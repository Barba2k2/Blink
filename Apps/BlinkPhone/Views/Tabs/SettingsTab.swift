import BlinkCore
import SwiftUI

struct SettingsTab: View {
  let session: PhoneSession
  let onUnpair: () -> Void
  @AppStorage("alertsEnabled") private var alertsEnabled = true
  @State private var confirmingUnpair = false

  var body: some View {
    NavigationStack {
      let appearance = LinkAppearanceHelper.appearance(for: session.link)
      Form {
        Section("Paired Mac") {
          Label {
            VStack(alignment: .leading) {
              Text(appearance.title)
              Text(appearance.detail).font(.caption).foregroundStyle(.secondary)
            }
          } icon: {
            Image(systemName: appearance.symbol).foregroundStyle(appearance.tint)
          }
          Button("Unpair", role: .destructive) { confirmingUnpair = true }
        }
        Section {
          Toggle("Notify me about changes", isOn: $alertsEnabled)
        } header: {
          Text("Alerts")
        } footer: {
          Text("Alerts are local notifications. iOS pauses Blink in the background, so they can be late or missing while it is closed.")
        }
        Section {
          LabeledContent("Version", value: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0")
        } header: {
          Text("About")
        } footer: {
          Text("Blink shows what your Mac reports. When the Mac stops answering, that is not the same as the internet being down.")
        }
      }
      .navigationTitle("Settings")
      .navigationBarTitleDisplayMode(.inline)
      .confirmationDialog("Unpair this Mac?", isPresented: $confirmingUnpair, titleVisibility: .visible) {
        Button("Unpair", role: .destructive, action: onUnpair)
      } message: {
        Text("You will need a new code to pair again.")
      }
      .onChange(of: alertsEnabled, initial: true) { _, enabled in session.alertsEnabled = enabled }
    }
  }
}
