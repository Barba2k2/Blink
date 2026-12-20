import SwiftUI

struct LaunchAtLoginView: View {
  let service: LaunchAtLoginService

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Toggle("Start at login", isOn: Binding(get: { service.isEnabled }, set: { service.setEnabled($0) }))
        .font(.caption)
      if service.needsApproval {
        Text("Approve Blink in System Settings > General > Login Items.")
          .font(.caption)
          .foregroundStyle(.secondary)
      }
      if service.lastChangeFailed {
        Text("Could not change the login setting.")
          .font(.caption)
          .foregroundStyle(.secondary)
      }
    }
  }
}
