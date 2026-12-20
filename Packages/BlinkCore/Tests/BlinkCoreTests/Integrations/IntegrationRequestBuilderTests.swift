import Foundation
import Testing
@testable import BlinkCore

@Suite struct IntegrationRequestBuilderTests {
  private let outage = Outage(startedAt: Date(timeIntervalSince1970: 0), endedAt: Date(timeIntervalSince1970: 134))

  private func body(_ request: URLRequest) -> String {
    String(data: request.httpBody ?? Data(), encoding: .utf8) ?? ""
  }

  @Test func nothingConfiguredSendsNothing() {
    #expect(IntegrationRequestBuilder.requests(for: outage, values: IntegrationValues()).isEmpty)
  }

  @Test func ntfyCarriesTitleAndDuration() {
    var values = IntegrationValues()
    values.ntfyURL = "https://ntfy.sh/my-topic"
    let (kind, request) = IntegrationRequestBuilder.requests(for: outage, values: values)[0]
    #expect(kind == .ntfy)
    #expect(request.httpMethod == "POST")
    #expect(request.value(forHTTPHeaderField: "Title") == "Connection restored")
    #expect(body(request) == "Back online after 2 min 14 s.")
  }

  @Test func webhookSendsJsonWithRealDuration() throws {
    var values = IntegrationValues()
    values.webhookURL = "https://hooks.example.com/blink"
    let request = IntegrationRequestBuilder.requests(for: outage, values: values)[0].1
    let json = try #require(try JSONSerialization.jsonObject(with: request.httpBody ?? Data()) as? [String: Any])
    #expect(json["event"] as? String == "connection_restored")
    #expect(json["durationSeconds"] as? Int == 134)
    #expect(json["startedAt"] as? String == "1970-01-01T00:00:00Z")
  }

  @Test func pushoverNeedsBothKeys() {
    var values = IntegrationValues()
    values.pushoverUser = "user-key"
    #expect(IntegrationRequestBuilder.requests(for: outage, values: values).isEmpty)
    values.pushoverToken = "app-token"
    let request = IntegrationRequestBuilder.requests(for: outage, values: values)[0].1
    #expect(request.url?.host() == "api.pushover.net")
    #expect(body(request).contains("token=app-token"))
    #expect(body(request).contains("user=user-key"))
  }

  @Test func plainHttpDestinationsAreSkipped() {
    var values = IntegrationValues()
    values.ntfyURL = "http://ntfy.sh/topic"
    values.webhookURL = "http://hooks.example.com"
    #expect(IntegrationRequestBuilder.requests(for: outage, values: values).isEmpty)
  }
}
