import Foundation

public enum StatusTimelineHelper {
  /// Offline spans: from an offline event to the next online, connected or lost one (open spans run to `now`).
  /// A lost contact ends the span: after it the iPhone cannot know whether the outage went on.
  static func spans(_ events: [StatusEvent], now: Date) -> [(start: StatusEvent, end: Date?)] {
    var result: [(StatusEvent, Date?)] = []
    var open: StatusEvent?
    for event in events.sorted(by: { $0.date < $1.date }) {
      switch event.kind {
      case .offline where open == nil: open = event
      case .online, .connected, .lost:
        if let start = open { result.append((start, event.date)) }
        open = nil
      default: break
      }
    }
    if let start = open { result.append((start, nil)) }
    return result
  }

  /// Newest first, each offline row with how long it lasted.
  public static func rows(_ events: [StatusEvent], now: Date = .now) -> [TimelineRow] {
    let spans = spans(events, now: now)
    return events.sorted { $0.date > $1.date }.map { event in
      guard event.kind == .offline, let span = spans.first(where: { $0.start.id == event.id }) else {
        return TimelineRow(event: event, duration: nil, isOngoing: false)
      }
      return TimelineRow(event: event, duration: (span.end ?? now).timeIntervalSince(event.date), isOngoing: span.end == nil)
    }
  }

  public static func days(_ rows: [TimelineRow], calendar: Calendar = .current) -> [TimelineDay] {
    let grouped = Dictionary(grouping: rows) { calendar.startOfDay(for: $0.event.date) }
    return grouped.keys.sorted(by: >).map { TimelineDay(day: $0, rows: grouped[$0] ?? []) }
  }

  /// Downtime reported by the Mac in the last `days` days; an outage still open counts up to `now`.
  public static func summary(_ events: [StatusEvent], days: Int = 7, now: Date = .now, calendar: Calendar = .current) -> DowntimeSummary {
    let window = DateInterval(start: calendar.date(byAdding: .day, value: -days, to: now) ?? now, end: now)
    let intervals = spans(events, now: now).compactMap { span -> DateInterval? in
      DateInterval(start: span.start.date, end: max(span.start.date, span.end ?? now)).intersection(with: window)
    }
    return DowntimeSummary(
      outageCount: intervals.count,
      totalSeconds: intervals.reduce(0) { $0 + $1.duration },
      lastOutage: intervals.max { $0.start < $1.start }
    )
  }
}
