import Testing

@testable import BlinkCore

@Suite struct MACAddressHelperTests {
  @Test func formatsLowercaseColonSeparated() {
    #expect(MACAddressHelper.text([0x00, 0x1A, 0x2B, 0x3C, 0x4D, 0xFF]) == "00:1a:2b:3c:4d:ff")
  }

  @Test func detectsLocallyAdministeredBit() {
    #expect(MACAddressHelper.isPrivate([0x02, 0, 0, 0, 0, 1]))
    #expect(MACAddressHelper.isPrivate([0xDA, 0xA1, 0x19, 0, 0, 1]))
    #expect(!MACAddressHelper.isPrivate([0x00, 0x1A, 0x2B, 0, 0, 1]))
  }
}
