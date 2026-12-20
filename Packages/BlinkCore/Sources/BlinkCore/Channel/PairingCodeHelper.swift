import Foundation

public enum PairingCodeHelper {
  public static let length = 8

  /// Eight digits typed on the iPhone; both sides derive the same key from it.
  public static func generate() -> String {
    var generator = SystemRandomNumberGenerator()
    return (0..<length).map { _ in String(Int.random(in: 0...9, using: &generator)) }.joined()
  }

  public static func isValid(_ code: String) -> Bool {
    code.count == length && code.allSatisfy(\.isASCII) && code.allSatisfy(\.isNumber)
  }
}
