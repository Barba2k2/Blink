public enum MacLinkStateHelper {
  public static func state(watchdog: SilenceWatchdog.State, lastKind: SignalKind?) -> MacLinkState {
    switch watchdog {
    case .waiting: .searching
    case .noCommunication: .noCommunication
    case .receiving: lastKind == .offline ? .offline : .online
    }
  }
}
