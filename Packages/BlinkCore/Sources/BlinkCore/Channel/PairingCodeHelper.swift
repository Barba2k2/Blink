import Foundation

public enum PairingCodeHelper {
  /// Eight digits typed on the iPhone; both sides derive the same key from it.
  public static func generate() -> String {
    var generator = SystemRandomNumberGenerator()
    return (0..<8).map { _ in String(Int.random(in: 0...9, using: &generator)) }.joined()
  }

  public static func isValid(_ code: String) -> Bool {
    code.count == 8 && code.allSatisfy(\.isASCII) && code.allSatisfy(\.isNumber)
  }
}
