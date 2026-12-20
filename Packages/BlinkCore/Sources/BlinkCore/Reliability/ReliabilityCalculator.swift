import Foundation

public enum ReliabilityCalculator {
  /// 100 × online time ÷ observed time inside `window`. Downtime only counts
  /// where the monitor was observing. Returns nil without observed time.
  /// Rounds down so 100 means zero downtime.
  public static func score(spans: [ObservationSpan], outages: [Outage], window: DateInterval) -> Int? {
    var observed: TimeInterval = 0
    var downtime: TimeInterval = 0
    for span in spans {
      guard let inWindow = span.interval.intersection(with: window) else { continue }
      observed += inWindow.duration
      for outage in outages {
        downtime += outage.interval.intersection(with: inWindow)?.duration ?? 0
      }
    }
    guard observed > 0 else { return nil }
    let ratio = max(0, observed - downtime) / observed
    return min(100, Int((ratio * 100).rounded(.down)))
  }
}
