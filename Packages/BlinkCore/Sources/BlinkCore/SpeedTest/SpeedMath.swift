import Foundation

public enum SpeedMath {
  public static func mbps(bytes: Int, seconds: Double) -> Double {
    guard seconds > 0 else { return 0 }
    return Double(bytes) * 8 / seconds / 1_000_000
  }

  public static func median(_ values: [Double]) -> Double {
    guard !values.isEmpty else { return 0 }
    let sorted = values.sorted()
    let middle = sorted.count / 2
    return sorted.count.isMultiple(of: 2) ? (sorted[middle - 1] + sorted[middle]) / 2 : sorted[middle]
  }
}
