public struct PathSnapshot: Sendable, Equatable {
  public let isSatisfied: Bool
  public let interfaceName: String?
  public let interfaceBSDName: String?
  public let gatewayHost: String?

  public init(isSatisfied: Bool, interfaceName: String?, gatewayHost: String?, interfaceBSDName: String? = nil) {
    self.isSatisfied = isSatisfied
    self.interfaceName = interfaceName
    self.interfaceBSDName = interfaceBSDName
    self.gatewayHost = gatewayHost
  }
}
