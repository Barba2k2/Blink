enum DeviceClassifierHelper {
  static func kind(address: String, ownAddress: String?, router: String?, rtspOpen: Bool) -> DeviceKind {
    if address == ownAddress { return .thisDevice }
    if address == router { return .router }
    return rtspOpen ? .possibleCamera : .unknown
  }
}
