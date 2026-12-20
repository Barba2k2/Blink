import AppKit
import SwiftUI

struct NotificationsBlockedView: View {
  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Label("Notifications are blocked", systemImage: "bell.slash")
        .font(.caption.bold())
      Text("Blink cannot warn you when the connection drops.")
        .font(.caption)
        .foregroundStyle(.secondary)
      Button("Open notification settings") {
        if let url = URL(string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension") {
          NSWorkspace.shared.open(url)
        }
      }
      .font(.caption)
    }
  }
}
