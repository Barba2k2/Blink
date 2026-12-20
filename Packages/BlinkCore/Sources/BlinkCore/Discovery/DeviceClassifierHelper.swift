enum DeviceClassifierHelper {
  /// `ownAddresses` are this Mac's addresses on every interface. `hint` is what Bonjour services
  /// suggest; this Mac and the router are decided by address first.
  static func kind(address: String, ownAddresses: Set<String>, router: String?, rtspOpen: Bool, hint: DeviceKind? = nil) -> DeviceKind {
    if ownAddresses.contains(address) { return .thisDevice }
    if address == router { return .router }
    if let hint, hint != .unknown { return hint }
    return rtspOpen ? .possibleCamera : .unknown
  }
}
