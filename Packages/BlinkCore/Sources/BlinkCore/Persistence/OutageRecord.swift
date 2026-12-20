import Foundation
import SwiftData

@Model
final class OutageRecord {
  @Attribute(.unique) var id: UUID
  var startedAt: Date
  var endedAt: Date

  init(outage: Outage) {
    id = outage.id
    startedAt = outage.startedAt
    endedAt = outage.endedAt
  }

  var outage: Outage { Outage(id: id, startedAt: startedAt, endedAt: endedAt) }
}
