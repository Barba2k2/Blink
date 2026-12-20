import Darwin
import Foundation

/// Reads the kernel ARP cache. Only macOS exposes it; iOS has no equivalent.
enum ARPTableReader {
  static func entries() -> [ARPEntry] {
    #if os(macOS)
      var mib: [Int32] = [CTL_NET, PF_ROUTE, 0, AF_INET, NET_RT_DUMP, 0]
      var size = 0
      guard sysctl(&mib, UInt32(mib.count), nil, &size, nil, 0) == 0, size > 0 else { return [] }
      var buffer = [UInt8](repeating: 0, count: size)
      guard sysctl(&mib, UInt32(mib.count), &buffer, &size, nil, 0) == 0 else { return [] }
      return parse(Array(buffer.prefix(size)))
    #else
      return []
    #endif
  }

  #if os(macOS)
    /// The route dump holds every route; ARP entries carry RTF_LLINFO and are an rt_msghdr,
    /// then a sockaddr_in (IP), then a sockaddr_dl (MAC).
    static func parse(_ buffer: [UInt8]) -> [ARPEntry] {
      var result: [ARPEntry] = []
      var offset = 0
      let headerSize = MemoryLayout<rt_msghdr>.size
      while offset + headerSize <= buffer.count {
        let header = buffer.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: offset, as: rt_msghdr.self) }
        let length = Int(header.rtm_msglen)
        guard length >= headerSize, offset + length <= buffer.count else { break }
        if header.rtm_flags & RTF_LLINFO != 0, let entry = entry(in: Array(buffer[offset + headerSize..<offset + length])) {
          result.append(entry)
        }
        offset += length
      }
      return result
    }

    private static func entry(in record: [UInt8]) -> ARPEntry? {
      guard record.count > 8, record[1] == UInt8(AF_INET) else { return nil }
      let addressLength = Int(record[0])
      let linkStart = (addressLength + 3) & ~3
      guard addressLength >= 8, record.count >= linkStart + 8, record[linkStart + 1] == UInt8(AF_LINK) else { return nil }
      let nameLength = Int(record[linkStart + 5])
      let macLength = Int(record[linkStart + 6])
      let macStart = linkStart + 8 + nameLength
      guard macLength == 6, record.count >= macStart + macLength else { return nil }
      let address = IPv4Helper.number(record[4..<8].map(String.init).joined(separator: "."))
      return address.map { ARPEntry(address: IPv4Helper.text($0), mac: Array(record[macStart..<macStart + macLength])) }
    }
  #endif
}
