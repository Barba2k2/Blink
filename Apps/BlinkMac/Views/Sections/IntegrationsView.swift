import BlinkCore
import SwiftUI

struct IntegrationsView: View {
  let settings: IntegrationSettings
  let dispatcher: IntegrationDispatcher

  var body: some View {
    DisclosureGroup("Return alerts (ntfy, webhook, Pushover)") {
      VStack(alignment: .leading, spacing: 4) {
        IntegrationFieldView(settings: settings, field: .ntfyURL, label: "ntfy topic URL", isSecret: false)
        IntegrationFieldView(settings: settings, field: .webhookURL, label: "Webhook URL", isSecret: false)
        IntegrationFieldView(settings: settings, field: .pushoverUser, label: "Pushover user key", isSecret: true)
        IntegrationFieldView(settings: settings, field: .pushoverToken, label: "Pushover app token", isSecret: true)
        Text("Sent once when the connection returns. HTTPS only. Values are kept in the Keychain.")
          .font(.caption2)
          .foregroundStyle(.secondary)
        if !dispatcher.failedKinds.isEmpty {
          Label("The last delivery failed for \(dispatcher.failedKinds.count) destination(s).", systemImage: "exclamationmark.triangle")
            .font(.caption2)
        }
        if settings.lastSaveFailed {
          Label("Could not save to the Keychain.", systemImage: "exclamationmark.triangle")
            .font(.caption2)
        }
      }
    }
    .font(.caption)
  }
}
