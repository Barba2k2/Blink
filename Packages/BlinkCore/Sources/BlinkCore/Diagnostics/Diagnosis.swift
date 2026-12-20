public enum Diagnosis: Sendable, Equatable {
  case healthy
  case macDisconnected(interface: String?)
  case routerUnreachable(gateway: String)
  case internetUnreachable(gateway: String)
  case inconclusive(InconclusiveReason)
}
