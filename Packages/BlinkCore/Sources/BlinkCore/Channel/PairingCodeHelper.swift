import Foundation
import Security

public enum PairingCodeHelper {
  /// Eight digits typed on the iPhone; both sides derive the same key from it.
  public static func generate() -> String {
    var bytes = [UInt8](repeating: 0, count: 8)
    _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
    return bytes.map { String($0 % 10) }.joined()
  }

  public static func isValid(_ code: String) -> Bool {
    code.count == 8 && code.allSatisfy(\.isASCII) && code.allSatisfy(\.isNumber)
  }
}
