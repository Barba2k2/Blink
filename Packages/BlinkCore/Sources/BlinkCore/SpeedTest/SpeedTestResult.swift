import Foundation

public struct SpeedTestResult: Sendable, Equatable, Identifiable {
  public let id: UUID
  public let date: Date
  public let downloadMbps: Double
  public let uploadMbps: Double
  public let idleLatencyMs: Double
  public let loadedLatencyMs: Double
  public let trigger: SpeedTrigger
  public let viaVPN: Bool

  public init(
    id: UUID = UUID(),
    date: Date,
    downloadMbps: Double,
    uploadMbps: Double,
    idleLatencyMs: Double,
    loadedLatencyMs: Double,
    trigger: SpeedTrigger,
    viaVPN: Bool
  ) {
    self.id = id
    self.date = date
    self.downloadMbps = downloadMbps
    self.uploadMbps = uploadMbps
    self.idleLatencyMs = idleLatencyMs
    self.loadedLatencyMs = loadedLatencyMs
    self.trigger = trigger
    self.viaVPN = viaVPN
  }
}
