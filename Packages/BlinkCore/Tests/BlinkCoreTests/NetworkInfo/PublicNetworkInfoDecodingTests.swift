import Foundation
import Testing
@testable import BlinkCore

@Suite struct PublicNetworkInfoDecodingTests {
  @Test func decodesIpinfoPayloadIgnoringExtraFields() throws {
    let json = Data(#"{"ip":"203.0.113.9","city":"X","country":"BR","org":"AS1 Example ISP"}"#.utf8)
    let info = try JSONDecoder().decode(PublicNetworkInfo.self, from: json)
    #expect(info == PublicNetworkInfo(address: "203.0.113.9", org: "AS1 Example ISP", country: "BR"))
  }
}
