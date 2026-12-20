import BlinkCore

enum StatusTextHelper {
  static func title(for status: ConnectionStatus) -> String {
    switch status {
    case .unknown: "Checking…"
    case .online: "Online"
    case .offline: "No internet access"
    }
  }
}
