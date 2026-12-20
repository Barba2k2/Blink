enum BonjourServiceHelper {
  /// Service types browsed to name devices; each one also hints at what the device is.
  static let kinds: [String: DeviceKind] = [
    "_ipp._tcp": .printer,
    "_printer._tcp": .printer,
    "_pdl-datastream._tcp": .printer,
    "_airplay._tcp": .mediaDevice,
    "_raop._tcp": .mediaDevice,
    "_googlecast._tcp": .mediaDevice,
    "_spotify-connect._tcp": .mediaDevice,
    "_rtsp._tcp": .possibleCamera,
    "_companion-link._tcp": .unknown,
    "_smb._tcp": .unknown,
    "_ssh._tcp": .unknown,
    "_http._tcp": .unknown,
    "_hap._tcp": .unknown
  ]

  static var serviceTypes: [String] { kinds.keys.sorted() }

  /// A more specific kind wins over `.unknown`; among specific kinds the first found stays.
  static func merged(_ current: DeviceKind, with new: DeviceKind) -> DeviceKind {
    current == .unknown ? new : current
  }

  /// `IPv4Address` text may carry an interface suffix such as `192.168.0.5%en0`.
  static func cleanAddress(_ text: String) -> String {
    String(text.prefix { $0 != "%" })
  }
}
