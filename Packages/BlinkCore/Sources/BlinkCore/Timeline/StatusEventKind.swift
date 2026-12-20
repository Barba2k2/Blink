public enum StatusEventKind: String, Codable, Sendable, Equatable {
  /// First contact with the Mac, or contact back after silence.
  case connected
  case offline
  case online
  /// The Mac stopped answering. Not the same as the internet being down.
  case lost
}
