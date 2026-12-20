public enum AlertMessageHelper {
  public static func message(for event: DetectionEvent) -> AlertMessage {
    switch event {
    case .wentOffline:
      AlertMessage(title: "No internet access", body: "The control checks are failing. The outage is being recorded.")
    case .recovered(let outage):
      AlertMessage(title: "Connection restored", body: "Back online after \(DurationTextHelper.text(seconds: outage.duration)).")
    }
  }
}
