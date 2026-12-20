public enum DiagnosisEngine {
  /// Walks Mac, router, internet in order and names the first stage that fails.
  /// `routerReachable` is nil when the router was not (or could not be) checked.
  public static func diagnose(path: PathSnapshot, routerReachable: Bool?, internetReachable: Bool) -> Diagnosis {
    if internetReachable { return .healthy }
    guard path.isSatisfied else { return .macDisconnected(interface: path.interfaceName) }
    guard let gateway = path.gatewayHost else { return .inconclusive(.noGatewayKnown) }
    return switch routerReachable {
    case true?: .internetUnreachable(gateway: gateway)
    case false?: .routerUnreachable(gateway: gateway)
    case nil: .inconclusive(.routerNotChecked)
    }
  }
}
