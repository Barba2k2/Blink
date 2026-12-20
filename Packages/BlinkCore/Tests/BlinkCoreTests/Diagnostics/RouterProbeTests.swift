import Testing
@testable import BlinkCore

@Suite struct RouterProbeTests {
  @Test func refusedConnectionCountsAsReachable() async {
    #expect(await RouterProbe.isReachable(host: "127.0.0.1", timeout: 2))
  }

  @Test func blackholeAddressIsUnreachable() async {
    // 192.0.2.1 is TEST-NET-1: never routed, so nothing can answer.
    #expect(await RouterProbe.isReachable(host: "192.0.2.1", timeout: 1) == false)
  }
}
