public enum IntegrationError: Error, Sendable, Equatable {
  case badStatus(Int)
  case keychain(Int32)
}
