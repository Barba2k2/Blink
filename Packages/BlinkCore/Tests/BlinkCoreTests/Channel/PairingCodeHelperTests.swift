import Testing

@testable import BlinkCore

@Suite struct PairingCodeHelperTests {
  @Test func generatedCodesAreValidEightDigits() {
    for _ in 0..<50 { #expect(PairingCodeHelper.isValid(PairingCodeHelper.generate())) }
  }

  @Test func rejectsBadCodes() {
    #expect(!PairingCodeHelper.isValid("1234567"))
    #expect(!PairingCodeHelper.isValid("1234567a"))
    #expect(!PairingCodeHelper.isValid("１２３４５６７８"))
  }
}
