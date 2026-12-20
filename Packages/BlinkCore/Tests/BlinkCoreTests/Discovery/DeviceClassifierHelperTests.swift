import Testing

@testable import BlinkCore

@Suite struct DeviceClassifierHelperTests {
  private func kind(address: String, ownAddresses: Set<String>, router: String?, rtspOpen: Bool, hint: DeviceKind? = nil) -> DeviceKind {
    DeviceClassifierHelper.kind(address: address, ownAddresses: ownAddresses, router: router, rtspOpen: rtspOpen, hint: hint)
  }

  @Test func ownAddressWinsOverEverything() {
    #expect(kind(address: "10.0.0.5", ownAddresses: ["10.0.0.5"], router: "10.0.0.5", rtspOpen: true) == .thisDevice)
  }

  @Test func routerIsRecognized() {
    #expect(kind(address: "10.0.0.1", ownAddresses: ["10.0.0.5"], router: "10.0.0.1", rtspOpen: false) == .router)
  }

  @Test func openRTSPPortIsOnlyAPossibleCamera() {
    #expect(kind(address: "10.0.0.9", ownAddresses: ["10.0.0.5"], router: "10.0.0.1", rtspOpen: true) == .possibleCamera)
    #expect(kind(address: "10.0.0.9", ownAddresses: ["10.0.0.5"], router: "10.0.0.1", rtspOpen: false) == .unknown)
  }
}
