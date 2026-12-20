import BlinkCore
import Foundation

enum DeviceKindTextHelper {
  static func label(for kind: DeviceKind) -> String? {
    switch kind {
    case .thisDevice: String(localized: "This Mac")
    case .router: String(localized: "Router")
    case .possibleCamera: String(localized: "Possible camera (estimate)")
    case .unknown: nil
    }
  }
}
