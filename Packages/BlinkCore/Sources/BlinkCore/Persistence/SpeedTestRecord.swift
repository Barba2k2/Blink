import Foundation
import SwiftData

@Model
final class SpeedTestRecord {
  @Attribute(.unique) var id: UUID
  var date: Date
  var downloadMbps: Double
  var uploadMbps: Double
  var idleLatencyMs: Double
  var loadedLatencyMs: Double
  var triggerRaw: String
  var viaVPN: Bool

  init(result: SpeedTestResult) {
    id = result.id
    date = result.date
    downloadMbps = result.downloadMbps
    uploadMbps = result.uploadMbps
    idleLatencyMs = result.idleLatencyMs
    loadedLatencyMs = result.loadedLatencyMs
    triggerRaw = result.trigger.rawValue
    viaVPN = result.viaVPN
  }

  var result: SpeedTestResult {
    SpeedTestResult(
      id: id, date: date, downloadMbps: downloadMbps, uploadMbps: uploadMbps,
      idleLatencyMs: idleLatencyMs, loadedLatencyMs: loadedLatencyMs,
      trigger: SpeedTrigger(rawValue: triggerRaw) ?? .manual, viaVPN: viaVPN
    )
  }
}
