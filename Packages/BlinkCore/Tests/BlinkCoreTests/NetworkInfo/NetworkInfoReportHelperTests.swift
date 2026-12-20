import Testing
@testable import BlinkCore

@Suite struct NetworkInfoReportHelperTests {
  private let info = NetworkInfo(
    interfaceName: "Wi-Fi", localIPv4: "192.168.0.20", subnetMask: "255.255.255.0",
    router: "192.168.0.1", dnsServers: ["1.1.1.1", "8.8.8.8"], isVPNLikelyActive: false
  )

  @Test func reportListsEveryLocalField() {
    let report = NetworkInfoReportHelper.report(info: info, publicInfo: nil)
    #expect(report.contains("Local IP: 192.168.0.20"))
    #expect(report.contains("DNS: 1.1.1.1, 8.8.8.8"))
    #expect(report.contains("VPN: not detected"))
    #expect(!report.contains("Public IP"))
  }

  @Test func reportAddsPublicBlockOnlyWhenKnown() {
    let known = PublicNetworkInfo(address: "203.0.113.9", org: "ISP", country: "BR")
    let report = NetworkInfoReportHelper.report(info: info, publicInfo: known)
    #expect(report.contains("Public IP: 203.0.113.9"))
    #expect(report.contains("Country: BR"))
  }

  @Test func missingValuesReadAsUnknown() {
    let empty = NetworkInfo(interfaceName: nil, localIPv4: nil, subnetMask: nil, router: nil, dnsServers: [], isVPNLikelyActive: true)
    let report = NetworkInfoReportHelper.report(info: empty, publicInfo: nil)
    #expect(report.contains("Local IP: unknown"))
    #expect(report.contains("DNS: unknown"))
    #expect(report.contains("VPN: likely active"))
  }

  @Test func tunnelNamesAreRecognised() {
    #expect(VPNInterfaceHelper.isTunnel(name: "utun4"))
    #expect(!VPNInterfaceHelper.isTunnel(name: "en0"))
  }
}
