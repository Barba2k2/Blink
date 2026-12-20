import Network

enum PathSnapshotProvider {
  static func current() async -> PathSnapshot {
    await withCheckedContinuation { continuation in
      let monitor = NWPathMonitor()
      let result = OneShot<PathSnapshot>(continuation) { monitor.cancel() }
      monitor.pathUpdateHandler = { path in result.finish(snapshot(from: path)) }
      monitor.start(queue: DispatchQueue(label: "blink.path-snapshot"))
    }
  }

  static func snapshot(from path: NWPath) -> PathSnapshot {
    PathSnapshot(
      isSatisfied: path.status == .satisfied,
      interfaceName: path.availableInterfaces.first.map(interfaceLabel),
      gatewayHost: gatewayHost(in: path),
      interfaceBSDName: path.availableInterfaces.first?.name
    )
  }

  private static func interfaceLabel(_ interface: NWInterface) -> String {
    switch interface.type {
    case .wifi: "Wi-Fi"
    case .wiredEthernet: "Ethernet"
    default: interface.name
    }
  }

  /// IPv4 gateway first; the address is cut before any "%interface" suffix.
  private static func gatewayHost(in path: NWPath) -> String? {
    let hosts = path.gateways.compactMap { endpoint -> NWEndpoint.Host? in
      if case .hostPort(let host, _) = endpoint { return host }
      return nil
    }
    let preferred = hosts.first { if case .ipv4 = $0 { true } else { false } } ?? hosts.first
    return preferred.map { String("\($0)".split(separator: "%").first ?? "") }
  }
}
