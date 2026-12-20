public enum SignalKind: String, Codable, Sendable, Equatable {
  case heartbeat
  case offline
  case online
}
