import Foundation

public enum SpeedTestSchedule: String, Sendable, CaseIterable {
  case manual
  case daily
  case weekly
  case monthly

  var interval: TimeInterval? {
    switch self {
    case .manual: nil
    case .daily: 86_400
    case .weekly: 7 * 86_400
    case .monthly: 30 * 86_400
    }
  }

  public func isDue(lastScheduledRun: Date?, now: Date) -> Bool {
    guard let interval else { return false }
    guard let lastScheduledRun else { return true }
    return now.timeIntervalSince(lastScheduledRun) >= interval
  }
}
