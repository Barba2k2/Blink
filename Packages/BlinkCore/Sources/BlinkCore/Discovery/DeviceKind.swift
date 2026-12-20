public enum DeviceKind: Sendable, Equatable {
  case thisDevice
  case router
  case printer
  case mediaDevice
  /// Estimate only: an open RTSP port (554) is common on IP cameras, not proof of one.
  case possibleCamera
  case unknown
}
