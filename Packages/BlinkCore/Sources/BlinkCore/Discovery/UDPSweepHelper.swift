import Darwin
import Foundation

/// One UDP datagram per host makes the kernel ARP for it, filling the ARP cache.
enum UDPSweepHelper {
  static func poke(_ hosts: [String]) {
    let descriptor = socket(AF_INET, SOCK_DGRAM, 0)
    guard descriptor >= 0 else { return }
    defer { close(descriptor) }
    var payload: UInt8 = 0
    for host in hosts {
      var target = sockaddr_in()
      target.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
      target.sin_family = sa_family_t(AF_INET)
      target.sin_port = UInt16(9).bigEndian
      guard inet_pton(AF_INET, host, &target.sin_addr) == 1 else { continue }
      let size = socklen_t(MemoryLayout<sockaddr_in>.size)
      withUnsafePointer(to: &target) { pointer in
        pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { _ = sendto(descriptor, &payload, 1, 0, $0, size) }
      }
    }
  }
}
