import Testing

@testable import BlinkCore

@Suite struct SubnetHostsHelperTests {
  @Test func slash24ListsAllOtherHosts() {
    let hosts = SubnetHostsHelper.hosts(address: "192.168.0.185", mask: "255.255.255.0")
    #expect(hosts.count == 253)
    #expect(hosts.first == "192.168.0.1")
    #expect(hosts.last == "192.168.0.254")
    #expect(!hosts.contains("192.168.0.185"))
  }

  @Test func smallSubnetStaysSmall() {
    let hosts = SubnetHostsHelper.hosts(address: "10.0.0.2", mask: "255.255.255.252")
    #expect(hosts == ["10.0.0.1"])
  }

  @Test func hugeSubnetIsCutToTheLocalSlash24() {
    let hosts = SubnetHostsHelper.hosts(address: "10.1.2.3", mask: "255.0.0.0")
    #expect(hosts.count == 253)
    #expect(hosts.allSatisfy { $0.hasPrefix("10.1.2.") })
  }

  @Test func invalidInputGivesNothing() {
    #expect(SubnetHostsHelper.hosts(address: "nope", mask: "255.255.255.0").isEmpty)
    #expect(SubnetHostsHelper.hosts(address: "10.0.0.1", mask: "255.255.255.255").isEmpty)
  }
}
