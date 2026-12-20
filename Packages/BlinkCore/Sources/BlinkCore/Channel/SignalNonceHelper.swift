import Foundation

enum SignalNonceHelper {
  static let length = 16

  static func generate() -> Data {
    var generator = SystemRandomNumberGenerator()
    return Data((0..<length).map { _ in UInt8.random(in: .min ... .max, using: &generator) })
  }
}
