enum VPNInterfaceHelper {
  /// Estimate: a tunnel interface that carries an IPv4 address. macOS keeps
  /// IPv6-only utun interfaces around even without a VPN, so those do not count.
  static func isTunnel(name: String) -> Bool {
    ["utun", "ipsec", "ppp", "tun"].contains { name.hasPrefix($0) }
  }
}
