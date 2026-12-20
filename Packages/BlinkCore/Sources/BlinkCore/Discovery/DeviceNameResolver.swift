import Darwin
import Foundation

enum DeviceNameResolver {
  /// Reverse lookup; local names usually come back through mDNS or the router's DNS.
  static func name(for address: String) async -> String? {
    await withCheckedContinuation { continuation in
      DispatchQueue.global(qos: .utility).async {
        continuation.resume(returning: lookup(address))
      }
    }
  }

  private static func lookup(_ address: String) -> String? {
    var target = sockaddr_in()
    target.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
    target.sin_family = sa_family_t(AF_INET)
    guard inet_pton(AF_INET, address, &target.sin_addr) == 1 else { return nil }
    var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
    let status = withUnsafePointer(to: &target) { pointer in
      pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) {
        getnameinfo($0, socklen_t(MemoryLayout<sockaddr_in>.size), &host, socklen_t(host.count), nil, 0, NI_NAMEREQD)
      }
    }
    return status == 0 ? CStringHelper.text(host) : nil
  }
}
