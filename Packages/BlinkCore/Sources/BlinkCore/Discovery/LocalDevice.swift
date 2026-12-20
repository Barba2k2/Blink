public struct LocalDevice: Sendable, Equatable, Identifiable {
  public let address: String
  public let macAddress: String?
  public let hostName: String?
  public let kind: DeviceKind
  /// Locally administered MAC: the device hides its real hardware address.
  public let usesPrivateMAC: Bool

  public var id: String { address }

  public init(address: String, macAddress: String?, hostName: String?, kind: DeviceKind, usesPrivateMAC: Bool) {
    self.address = address
    self.macAddress = macAddress
    self.hostName = hostName
    self.kind = kind
    self.usesPrivateMAC = usesPrivateMAC
  }
}
