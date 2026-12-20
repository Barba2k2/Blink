import BlinkCore
import SwiftUI

enum StatusTintHelper {
  static func tint(for status: ConnectionStatus) -> Color {
    switch status {
    case .unknown: .blue
    case .online: .green
    case .offline: .red
    }
  }
}
