import Foundation

public enum SpeedStatistics {
  /// Mean of the results from the last `days` days, or nil when there are none.
  public static func averages(of results: [SpeedTestResult], lastDays days: Int, now: Date) -> SpeedAverages? {
    let cutoff = now.addingTimeInterval(-Double(days) * 86_400)
    let recent = results.filter { $0.date >= cutoff && $0.date <= now }
    guard !recent.isEmpty else { return nil }
    let count = Double(recent.count)
    return SpeedAverages(
      downloadMbps: recent.reduce(0) { $0 + $1.downloadMbps } / count,
      uploadMbps: recent.reduce(0) { $0 + $1.uploadMbps } / count,
      idleLatencyMs: recent.reduce(0) { $0 + $1.idleLatencyMs } / count,
      count: recent.count
    )
  }
}
