import Foundation

public enum UptimeHelper {
  /// Downtime reported by the Mac for each of the last `count` days, oldest first, today last.
  public static func days(_ events: [StatusEvent], count: Int = 7, now: Date = .now, calendar: Calendar = .current) -> [DayDowntime] {
    let spans = StatusTimelineHelper.spans(events, now: now).map {
      DateInterval(start: $0.start.date, end: max($0.start.date, $0.end ?? now))
    }
    let today = calendar.startOfDay(for: now)
    return (0..<count).reversed().compactMap { back -> DayDowntime? in
      guard let start = calendar.date(byAdding: .day, value: -back, to: today),
        let end = calendar.date(byAdding: .day, value: 1, to: start)
      else { return nil }
      let day = DateInterval(start: start, end: end)
      return DayDowntime(day: start, seconds: spans.reduce(0) { $0 + ($1.intersection(with: day)?.duration ?? 0) })
    }
  }

  /// Share of the observed window the Mac had internet, from 0 to 1.
  public static func uptime(_ days: [DayDowntime], now: Date = .now) -> Double {
    guard let first = days.first?.day else { return 1 }
    let window = now.timeIntervalSince(first)
    guard window > 0 else { return 1 }
    return max(0, 1 - days.reduce(0) { $0 + $1.seconds } / window)
  }
}
