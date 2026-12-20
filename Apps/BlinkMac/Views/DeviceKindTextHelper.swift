import BlinkCore

enum DeviceKindTextHelper {
  static func label(for kind: DeviceKind) -> String? {
    switch kind {
    case .thisDevice: "This Mac"
    case .router: "Router"
    case .possibleCamera: "Possible camera (estimate)"
    case .unknown: nil
    }
  }
}
