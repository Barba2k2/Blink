enum SubnetHostsHelper {
  /// Larger subnets than a /22 are cut down to the /24 around `address`.
  static let largestHostBits: UInt32 = 1023

  static func hosts(address: String, mask: String) -> [String] {
    guard let own = IPv4Helper.number(address), var maskBits = IPv4Helper.number(mask), maskBits != 0 else { return [] }
    if ~maskBits > largestHostBits { maskBits = 0xFFFF_FF00 }
    let network = own & maskBits
    let broadcast = network | ~maskBits
    guard broadcast - network >= 2 else { return [] }
    return (network + 1..<broadcast).filter { $0 != own }.map(IPv4Helper.text)
  }
}
