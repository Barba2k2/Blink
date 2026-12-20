import Darwin

enum IPv4Helper {
  static func number(_ text: String) -> UInt32? {
    var address = in_addr()
    guard inet_pton(AF_INET, text, &address) == 1 else { return nil }
    return UInt32(bigEndian: address.s_addr)
  }

  static func text(_ number: UInt32) -> String {
    var address = in_addr(s_addr: number.bigEndian)
    var buffer = [CChar](repeating: 0, count: Int(INET_ADDRSTRLEN))
    inet_ntop(AF_INET, &address, &buffer, socklen_t(buffer.count))
    return CStringHelper.text(buffer)
  }
}
