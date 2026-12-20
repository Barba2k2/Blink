public enum SpeedTestPhase: Sendable, Equatable {
  case idle
  case measuringLatency
  case downloading
  case uploading
}
