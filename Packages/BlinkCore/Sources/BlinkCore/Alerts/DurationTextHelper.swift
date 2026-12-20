import Foundation

public enum DurationTextHelper {
  public static func text(seconds: TimeInterval) -> String {
    let total = max(0, Int(seconds.rounded()))
    let hours = total / 3600
    let minutes = (total % 3600) / 60
    let remainder = total % 60
    if hours > 0 {
      return minutes == 0 ? "\(hours) h" : "\(hours) h \(minutes) min"
    }
    if minutes > 0 {
      return remainder == 0 ? "\(minutes) min" : "\(minutes) min \(remainder) s"
    }
    return "\(remainder) s"
  }
}
