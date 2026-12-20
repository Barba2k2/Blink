import Foundation
import SwiftData

@Model
final class ObservationSpanRecord {
  @Attribute(.unique) var id: UUID
  var startedAt: Date
  var endedAt: Date

  init(span: ObservationSpan) {
    id = span.id
    startedAt = span.startedAt
    endedAt = span.endedAt
  }

  var span: ObservationSpan { ObservationSpan(id: id, startedAt: startedAt, endedAt: endedAt) }
}
