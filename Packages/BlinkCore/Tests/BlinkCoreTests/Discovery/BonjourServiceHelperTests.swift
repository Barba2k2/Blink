import Testing

@testable import BlinkCore

@Suite struct BonjourServiceHelperTests {
  private func kind(address: String, ownAddresses: Set<String>, router: String?, rtspOpen: Bool, hint: DeviceKind? = nil) -> DeviceKind {
    DeviceClassifierHelper.kind(address: address, ownAddresses: ownAddresses, router: router, rtspOpen: rtspOpen, hint: hint)
  }

  @Test func specificKindWinsOverUnknown() {
    #expect(BonjourServiceHelper.merged(.unknown, with: .printer) == .printer)
    #expect(BonjourServiceHelper.merged(.printer, with: .unknown) == .printer)
    #expect(BonjourServiceHelper.merged(.printer, with: .mediaDevice) == .printer)
  }

  @Test func interfaceSuffixIsRemoved() {
    #expect(BonjourServiceHelper.cleanAddress("192.168.0.5%en0") == "192.168.0.5")
    #expect(BonjourServiceHelper.cleanAddress("192.168.0.5") == "192.168.0.5")
  }

  @Test func printersAndMediaAreClassified() {
    #expect(BonjourServiceHelper.kinds["_ipp._tcp"] == .printer)
    #expect(BonjourServiceHelper.kinds["_airplay._tcp"] == .mediaDevice)
  }

  @Test func bonjourHintDoesNotOverrideRouterOrSelf() {
    #expect(kind(address: "10.0.0.1", ownAddresses: ["10.0.0.5"], router: "10.0.0.1", rtspOpen: false, hint: .printer) == .router)
    #expect(kind(address: "10.0.0.9", ownAddresses: ["10.0.0.5"], router: "10.0.0.1", rtspOpen: true, hint: .printer) == .printer)
  }
}
