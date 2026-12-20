import BlinkCore

@MainActor
final class EventLog {
  private(set) var events: [DetectionEvent] = []

  func append(_ event: DetectionEvent) { events.append(event) }
}
