import Foundation

enum NetworkInfoProvider {
  static func current(path: PathSnapshot) -> NetworkInfo {
    let addresses = InterfaceAddressReader.ipv4Addresses()
    let primary = addresses.first { $0.name == path.interfaceBSDName }
    return NetworkInfo(
      interfaceName: path.interfaceName,
      localIPv4: primary?.address,
      subnetMask: primary?.mask,
      router: path.gatewayHost,
      dnsServers: DNSServerReader.servers(),
      isVPNLikelyActive: addresses.contains { VPNInterfaceHelper.isTunnel(name: $0.name) }
    )
  }
}
