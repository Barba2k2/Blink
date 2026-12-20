import BlinkCore
import Foundation

enum StatusTextHelper {
  static func title(for status: ConnectionStatus) -> String {
    switch status {
    case .unknown: String(localized: "Checking…")
    case .online: String(localized: "Online")
    case .offline: String(localized: "No internet access")
    }
  }
}
