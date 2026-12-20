import Testing

@testable import BlinkCore

@Suite struct DeviceClassifierHelperTests {
  @Test func ownAddressWinsOverEverything() {
    #expect(DeviceClassifierHelper.kind(address: "10.0.0.5", ownAddress: "10.0.0.5", router: "10.0.0.5", rtspOpen: true) == .thisDevice)
  }

  @Test func routerIsRecognized() {
    #expect(DeviceClassifierHelper.kind(address: "10.0.0.1", ownAddress: "10.0.0.5", router: "10.0.0.1", rtspOpen: false) == .router)
  }

  @Test func openRTSPPortIsOnlyAPossibleCamera() {
    #expect(DeviceClassifierHelper.kind(address: "10.0.0.9", ownAddress: "10.0.0.5", router: "10.0.0.1", rtspOpen: true) == .possibleCamera)
    #expect(DeviceClassifierHelper.kind(address: "10.0.0.9", ownAddress: "10.0.0.5", router: "10.0.0.1", rtspOpen: false) == .unknown)
  }
}
