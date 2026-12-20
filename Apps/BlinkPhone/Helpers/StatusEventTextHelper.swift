import BlinkCore
import SwiftUI

enum StatusEventTextHelper {
  static func title(for kind: StatusEventKind) -> String {
    switch kind {
    case .connected: String(localized: "Connected to your Mac")
    case .offline: String(localized: "Mac lost internet")
    case .online: String(localized: "Internet is back")
    case .lost: String(localized: "Lost contact with the Mac")
    }
  }

  static func detail(for kind: StatusEventKind) -> String? {
    switch kind {
    case .connected: String(localized: "Blink is receiving updates.")
    case .lost: String(localized: "Your Mac stopped answering.")
    case .offline, .online: nil
    }
  }

  static func symbol(for kind: StatusEventKind) -> String {
    switch kind {
    case .connected: "link"
    case .offline: "wifi.slash"
    case .online: "wifi"
    case .lost: "questionmark.circle"
    }
  }

  static func tint(for kind: StatusEventKind) -> Color {
    switch kind {
    case .connected: .blue
    case .offline: .red
    case .online: .green
    case .lost: .orange
    }
  }
}
