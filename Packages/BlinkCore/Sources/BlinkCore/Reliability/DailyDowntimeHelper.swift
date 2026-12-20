import Foundation

public enum DailyDowntimeHelper {
  /// Downtime per calendar day for the last `days` days, today last. An outage that crosses
  /// midnight is split between the days it touches. Days without outages are included at 0.
  public static func totals(
    outages: [Outage], days: Int = 30, now: Date = .now, calendar: Calendar = .current
  ) -> [DailyDowntime] {
    let today = calendar.startOfDay(for: now)
    return (0..<days).reversed().compactMap { offset in
      guard let start = calendar.date(byAdding: .day, value: -offset, to: today),
        let end = calendar.date(byAdding: .day, value: 1, to: start)
      else { return nil }
      let day = DateInterval(start: start, end: end)
      let seconds = outages.reduce(0) { $0 + ($1.interval.intersection(with: day)?.duration ?? 0) }
      return DailyDowntime(day: start, seconds: seconds)
    }
  }
}
