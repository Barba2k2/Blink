import Foundation

enum MACAddressHelper {
  static func text(_ bytes: [UInt8]) -> String {
    bytes.map { String(format: "%02x", $0) }.joined(separator: ":")
  }

  /// Bit 1 of the first octet marks a locally administered (usually randomized) address.
  static func isPrivate(_ bytes: [UInt8]) -> Bool {
    (bytes.first ?? 0) & 0x02 != 0
  }
}
