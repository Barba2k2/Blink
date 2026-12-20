import Testing
@testable import BlinkCore

@Suite struct CustomEndpointValidatorTests {
  @Test func acceptsHttpsOnly() {
    let urls = CustomEndpointValidator.targets(from: ["http://insecure.example", "https://api.example.com/health"])
    #expect(urls.map(\.absoluteString) == ["https://api.example.com/health"])
  }

  @Test func ignoresBlankAndMalformed() {
    #expect(CustomEndpointValidator.targets(from: ["", "   ", "not a url", "https://"]).isEmpty)
  }

  @Test func keepsAtMostTwo() {
    let urls = CustomEndpointValidator.targets(from: ["https://a.example", "https://b.example", "https://c.example"])
    #expect(urls.count == 2)
  }

  @Test func trimsWhitespace() {
    #expect(CustomEndpointValidator.targets(from: ["  https://a.example/x \n"]).count == 1)
  }
}
