import Darwin
import Foundation

struct InterfaceAddress: Equatable {
  let name: String
  let address: String
  let mask: String?
}

enum InterfaceAddressReader {
  static func ipv4Addresses() -> [InterfaceAddress] {
    var list: UnsafeMutablePointer<ifaddrs>?
    guard getifaddrs(&list) == 0, let first = list else { return [] }
    defer { freeifaddrs(list) }
    var result: [InterfaceAddress] = []
    for pointer in sequence(first: first, next: { $0.pointee.ifa_next }) {
      let entry = pointer.pointee
      guard let sockaddr = entry.ifa_addr, sockaddr.pointee.sa_family == UInt8(AF_INET),
        Int32(entry.ifa_flags) & IFF_UP != 0,
        let address = numeric(sockaddr)
      else { continue }
      result.append(
        InterfaceAddress(
          name: String(cString: entry.ifa_name),
          address: address,
          mask: entry.ifa_netmask.flatMap { numeric($0) }
        )
      )
    }
    return result
  }

  private static func numeric(_ sockaddr: UnsafePointer<sockaddr>) -> String? {
    var buffer = [CChar](repeating: 0, count: Int(NI_MAXHOST))
    let status = getnameinfo(
      sockaddr, socklen_t(sockaddr.pointee.sa_len), &buffer, socklen_t(buffer.count), nil, 0, NI_NUMERICHOST
    )
    return status == 0 ? String(cString: buffer) : nil
  }
}
