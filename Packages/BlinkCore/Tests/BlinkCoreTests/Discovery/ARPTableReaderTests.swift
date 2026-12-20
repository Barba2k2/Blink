import Darwin
import Testing

@testable import BlinkCore

#if os(macOS)
  @Suite struct ARPTableReaderTests {
    private func record(address: [UInt8], mac: [UInt8], macLength: UInt8 = 6, flags: Int32 = RTF_LLINFO) -> [UInt8] {
      let address: [UInt8] = [16, UInt8(AF_INET), 0, 0] + address + [UInt8](repeating: 0, count: 8)
      let link: [UInt8] = [20, UInt8(AF_LINK), 1, 0, 6, 0, macLength, 0] + mac + [UInt8](repeating: 0, count: 6)
      let length = MemoryLayout<rt_msghdr>.size + address.count + link.count
      var header = [UInt8](repeating: 0, count: MemoryLayout<rt_msghdr>.size)
      header[0] = UInt8(length & 0xFF)
      header[1] = UInt8(length >> 8)
      withUnsafeBytes(of: flags) { header.replaceSubrange(8..<12, with: $0) }
      return header + address + link
    }

    @Test func parsesTwoRecords() {
      let first = record(address: [192, 168, 0, 1], mac: [0, 1, 2, 3, 4, 5])
      let buffer = first + record(address: [192, 168, 0, 7], mac: [0xDA, 0, 0, 0, 0, 9])
      let entries = ARPTableReader.parse(buffer)
      #expect(entries.map(\.address) == ["192.168.0.1", "192.168.0.7"])
      #expect(entries[1].mac == [0xDA, 0, 0, 0, 0, 9])
    }

    @Test func skipsIncompleteEntriesWithoutMAC() {
      let buffer = record(address: [10, 0, 0, 3], mac: [], macLength: 0)
      #expect(ARPTableReader.parse(buffer).isEmpty)
    }

    @Test func ignoresRoutesWithoutLinkLayerInfo() {
      let buffer = record(address: [10, 0, 0, 3], mac: [0, 1, 2, 3, 4, 5], flags: 0)
      #expect(ARPTableReader.parse(buffer).isEmpty)
    }

    @Test func truncatedBufferDoesNotCrash() {
      let buffer = record(address: [10, 0, 0, 3], mac: [0, 1, 2, 3, 4, 5])
      #expect(ARPTableReader.parse(Array(buffer.dropLast(5))).isEmpty)
    }
  }
#endif
