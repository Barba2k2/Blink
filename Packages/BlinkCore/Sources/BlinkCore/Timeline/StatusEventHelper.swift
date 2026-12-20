import Foundation

public enum StatusEventHelper {
  /// The event to record when the link state changes; nil when nothing is worth recording.
  public static func event(from old: MacLinkState, to new: MacLinkState, at date: Date) -> StatusEvent? {
    switch (old, new) {
    case (_, .searching): nil
    case (.offline, .online): StatusEvent(kind: .online, date: date)
    case (_, .online): StatusEvent(kind: .connected, date: date)
    case (_, .offline): StatusEvent(kind: .offline, date: date)
    case (_, .noCommunication): StatusEvent(kind: .lost, date: date)
    }
  }
}
