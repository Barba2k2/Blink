import Foundation
import Security

enum SignalNonceHelper {
  static let length = 16

  static func generate() -> Data {
    var bytes = [UInt8](repeating: 0, count: length)
    _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
    return Data(bytes)
  }
}
