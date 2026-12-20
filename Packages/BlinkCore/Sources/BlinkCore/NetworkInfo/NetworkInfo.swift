public struct NetworkInfo: Sendable, Equatable {
  public let interfaceName: String?
  public let localIPv4: String?
  public let subnetMask: String?
  public let router: String?
  public let dnsServers: [String]
  public let isVPNLikelyActive: Bool

  public init(
    interfaceName: String?,
    localIPv4: String?,
    subnetMask: String?,
    router: String?,
    dnsServers: [String],
    isVPNLikelyActive: Bool
  ) {
    self.interfaceName = interfaceName
    self.localIPv4 = localIPv4
    self.subnetMask = subnetMask
    self.router = router
    self.dnsServers = dnsServers
    self.isVPNLikelyActive = isVPNLikelyActive
  }
}
