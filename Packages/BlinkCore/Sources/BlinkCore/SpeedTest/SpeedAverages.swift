public struct SpeedAverages: Sendable, Equatable {
  public let downloadMbps: Double
  public let uploadMbps: Double
  public let idleLatencyMs: Double
  public let count: Int

  public init(downloadMbps: Double, uploadMbps: Double, idleLatencyMs: Double, count: Int) {
    self.downloadMbps = downloadMbps
    self.uploadMbps = uploadMbps
    self.idleLatencyMs = idleLatencyMs
    self.count = count
  }
}
