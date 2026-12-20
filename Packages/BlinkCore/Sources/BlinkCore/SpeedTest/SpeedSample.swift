public struct SpeedSample: Sendable, Equatable {
  public let downloadMbps: Double
  public let uploadMbps: Double
  public let idleLatencyMs: Double
  public let loadedLatencyMs: Double
}
