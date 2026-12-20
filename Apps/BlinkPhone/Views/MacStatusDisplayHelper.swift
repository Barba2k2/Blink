import BlinkCore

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
      MacStatusDisplay(symbol: waitingSymbol, title: "Looking for your Mac", detail: "Keep Blink open on the Mac, on the same network.")
    case .noCommunication:
      MacStatusDisplay(
        symbol: "questionmark.circle", title: "No communication",
        detail: "Your Mac stopped answering. This is not the same as the internet being down."
      )
    case .receiving:
      if lastKind == .offline {
        MacStatusDisplay(symbol: "wifi.slash", title: "Mac is offline", detail: "Blink on your Mac reports no internet.")
      } else {
        MacStatusDisplay(symbol: "wifi", title: "Mac is online", detail: "Blink on your Mac reports internet.")
      }
    }
  }
}
