import Foundation

public struct MonitorConfiguration: Sendable, Equatable {
  public var controlTargets: [URL]
  public var interval: Duration
  public var requestTimeout: TimeInterval
  public var failuresToConfirmOutage: Int
  public var reliabilityWindow: TimeInterval

  // Placeholder targets: PRD leaves the default destinations open.
  public init(
    controlTargets: [URL] = [
      URL(string: "https://www.gstatic.com/generate_204")!,
      URL(string: "https://www.cloudflare.com/cdn-cgi/trace")!
    ],
    interval: Duration = .seconds(15),
    requestTimeout: TimeInterval = 5,
    failuresToConfirmOutage: Int = 2,
    reliabilityWindow: TimeInterval = 30 * 24 * 3600
  ) {
    self.controlTargets = controlTargets
    self.interval = interval
    self.requestTimeout = requestTimeout
    self.failuresToConfirmOutage = failuresToConfirmOutage
    self.reliabilityWindow = reliabilityWindow
  }

  /// Longer than this between two checks means the Mac was asleep or the app was off.
  public var maxObservationGap: TimeInterval {
    Double(interval.components.seconds) * 2 + requestTimeout * 2
  }
}
