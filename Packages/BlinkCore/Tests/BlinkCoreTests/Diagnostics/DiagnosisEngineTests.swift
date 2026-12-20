import Testing
@testable import BlinkCore

@Suite struct DiagnosisEngineTests {
  private let connected = PathSnapshot(isSatisfied: true, interfaceName: "Wi-Fi", gatewayHost: "192.168.0.1")

  @Test func internetUpIsHealthyWhateverTheRest() {
    let path = PathSnapshot(isSatisfied: false, interfaceName: nil, gatewayHost: nil)
    #expect(DiagnosisEngine.diagnose(path: path, routerReachable: nil, internetReachable: true) == .healthy)
  }

  @Test func noRouteMeansMacDisconnected() {
    let path = PathSnapshot(isSatisfied: false, interfaceName: "Wi-Fi", gatewayHost: nil)
    #expect(
      DiagnosisEngine.diagnose(path: path, routerReachable: nil, internetReachable: false)
        == .macDisconnected(interface: "Wi-Fi")
    )
  }

  @Test func routerSilentMeansRouterUnreachable() {
    #expect(
      DiagnosisEngine.diagnose(path: connected, routerReachable: false, internetReachable: false)
        == .routerUnreachable(gateway: "192.168.0.1")
    )
  }

  @Test func routerAnsweringButNoInternetBlamesPastTheRouter() {
    #expect(
      DiagnosisEngine.diagnose(path: connected, routerReachable: true, internetReachable: false)
        == .internetUnreachable(gateway: "192.168.0.1")
    )
  }

  @Test func missingGatewayIsInconclusive() {
    let path = PathSnapshot(isSatisfied: true, interfaceName: "Wi-Fi", gatewayHost: nil)
    #expect(
      DiagnosisEngine.diagnose(path: path, routerReachable: nil, internetReachable: false)
        == .inconclusive(.noGatewayKnown)
    )
  }

  @Test func uncheckedRouterIsInconclusiveNotBlamed() {
    #expect(
      DiagnosisEngine.diagnose(path: connected, routerReachable: nil, internetReachable: false)
        == .inconclusive(.routerNotChecked)
    )
  }
}
