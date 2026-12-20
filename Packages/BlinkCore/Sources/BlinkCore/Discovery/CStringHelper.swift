import Foundation

enum CStringHelper {
  static func text(_ buffer: [CChar]) -> String {
    String(bytes: buffer.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }, encoding: .utf8) ?? ""
  }
}
