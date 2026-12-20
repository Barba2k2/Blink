public protocol SecretStoring: Sendable {
  func read(_ key: String) -> String?
  func write(_ value: String?, for key: String) throws
}
