public enum NetworkInfoReportHelper {
  public static func report(info: NetworkInfo, publicInfo: PublicNetworkInfo?) -> String {
    var lines = [
      "Interface: \(info.interfaceName ?? "unknown")",
      "Local IP: \(info.localIPv4 ?? "unknown")",
      "Subnet mask: \(info.subnetMask ?? "unknown")",
      "Router: \(info.router ?? "unknown")",
      "DNS: \(info.dnsServers.isEmpty ? "unknown" : info.dnsServers.joined(separator: ", "))",
      "VPN: \(info.isVPNLikelyActive ? "likely active" : "not detected")"
    ]
    if let publicInfo {
      lines.append("Public IP: \(publicInfo.address)")
      lines.append("Provider: \(publicInfo.org ?? "unknown")")
      lines.append("Country: \(publicInfo.country ?? "unknown")")
    }
    return lines.joined(separator: "\n")
  }
}
