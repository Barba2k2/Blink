import Foundation
import Observation

/// Keeps the newest events across launches, oldest first.
@MainActor
@Observable
public final class StatusEventStore {
  public static let limit = 300
  public private(set) var events: [StatusEvent]
  @ObservationIgnored private let defaults: UserDefaults
  @ObservationIgnored private let key = "statusEvents"

  public init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
    events = defaults.data(forKey: "statusEvents").flatMap { try? JSONDecoder().decode([StatusEvent].self, from: $0) } ?? []
  }

  public func append(_ event: StatusEvent) {
    events = Array((events + [event]).suffix(Self.limit))
    save()
  }

  public func clear() {
    events = []
    save()
  }

  private func save() {
    defaults.set(try? JSONEncoder().encode(events), forKey: key)
  }
}
