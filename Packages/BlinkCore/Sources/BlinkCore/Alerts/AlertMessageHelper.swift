import Foundation

public enum AlertMessageHelper {
  public static func message(for event: DetectionEvent) -> AlertMessage {
    switch event {
    case .wentOffline:
      return AlertMessage(
        title: String(localized: "No internet access", bundle: .module),
        body: String(localized: "The control checks are failing. The outage is being recorded.", bundle: .module)
      )
    case .recovered(let outage):
      let duration = DurationTextHelper.text(seconds: outage.duration)
      return AlertMessage(
        title: String(localized: "Connection restored", bundle: .module),
        body: String(localized: "Back online after \(duration).", bundle: .module)
      )
    }
  }
}
