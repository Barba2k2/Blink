import BlinkCore
import SwiftUI

enum LinkAppearanceHelper {
  static func appearance(for state: MacLinkState) -> LinkAppearance {
    switch state {
    case .searching:
      LinkAppearance(
        symbol: "magnifyingglass", title: String(localized: "Looking for your Mac"),
        detail: String(localized: "Keep Blink open on the Mac, on the same network."), tint: .blue
      )
    case .online:
      LinkAppearance(
        symbol: "wifi", title: String(localized: "Mac is online"),
        detail: String(localized: "Blink on your Mac reports internet."), tint: .green
      )
    case .offline:
      LinkAppearance(
        symbol: "wifi.slash", title: String(localized: "Mac is offline"),
        detail: String(localized: "Blink on your Mac reports no internet."), tint: .red
      )
    case .noCommunication:
      LinkAppearance(
        symbol: "questionmark.circle", title: String(localized: "No communication"),
        detail: String(localized: "Your Mac stopped answering. This is not the same as the internet being down."), tint: .orange
      )
    }
  }
}
