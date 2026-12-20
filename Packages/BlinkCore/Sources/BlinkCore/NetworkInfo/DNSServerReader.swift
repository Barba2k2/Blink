import Foundation
#if os(macOS)
import SystemConfiguration
#endif

enum DNSServerReader {
  static func servers() -> [String] {
    #if os(macOS)
    guard let store = SCDynamicStoreCreate(nil, "app.blink.dns" as CFString, nil, nil),
      let value = SCDynamicStoreCopyValue(store, "State:/Network/Global/DNS" as CFString) as? [String: Any]
    else { return [] }
    return value["ServerAddresses"] as? [String] ?? []
    #else
    return []
    #endif
  }
}
