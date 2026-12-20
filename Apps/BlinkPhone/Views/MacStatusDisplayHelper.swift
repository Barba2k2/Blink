import BlinkCore
import Foundation

struct MacStatusDisplay: Equatable {
  let symbol: String
  let title: String
  let detail: String
}

enum MacStatusDisplayHelper {
  static let waitingSymbol = "magnifyingglass"

  static func display(state: SilenceWatchdog.State, lastKind: SignalKind?) -> MacStatusDisplay {
    switch state {
    case .waiting:
      MacStatusDisplay(
        symbol: waitingSymbol, title: String(localized: "Looking for your Mac"),
        detail: String(localized: "Keep Blink open on the Mac, on the same network.")
      )
    case .noCommunication:
      MacStatusDisplay(
        symbol: "questionmark.circle", title: String(localized: "No communication"),
        detail: String(localized: "Your Mac stopped answering. This is not the same as the internet being down.")
      )
    case .receiving:
      if lastKind == .offline {
        MacStatusDisplay(
          symbol: "wifi.slash", title: String(localized: "Mac is offline"),
          detail: String(localized: "Blink on your Mac reports no internet.")
        )
      } else {
        MacStatusDisplay(
          symbol: "wifi", title: String(localized: "Mac is online"),
          detail: String(localized: "Blink on your Mac reports internet.")
        )
      }
    }
  }
}
