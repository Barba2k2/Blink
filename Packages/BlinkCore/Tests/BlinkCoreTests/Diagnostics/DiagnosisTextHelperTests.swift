import Testing
@testable import BlinkCore

@Suite struct DiagnosisTextHelperTests {
  @Test func routerOkNoInternetMessage() {
    let text = DiagnosisTextHelper.text(for: .internetUnreachable(gateway: "10.0.0.1"))
    #expect(text.title == "Connected, but no internet")
    #expect(text.detail.contains("10.0.0.1"))
  }

  @Test func routerSilentMessageMentionsLocalNetworkCaveat() {
    #expect(DiagnosisTextHelper.text(for: .routerUnreachable(gateway: "10.0.0.1")).detail.contains("Local Network"))
  }

  @Test func inconclusiveDoesNotNameAStage() {
    #expect(DiagnosisTextHelper.text(for: .inconclusive(.noGatewayKnown)).detail.contains("unknown"))
  }
}
