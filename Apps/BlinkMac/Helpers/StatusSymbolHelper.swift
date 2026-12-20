import BlinkCore

enum StatusSymbolHelper {
  static func symbolName(for status: ConnectionStatus) -> String {
    switch status {
    case .unknown: "questionmark.circle"
    case .online: "wifi"
    case .offline: "wifi.slash"
    }
  }
}
