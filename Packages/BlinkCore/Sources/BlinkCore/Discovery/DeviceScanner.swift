import Foundation

enum DeviceScanner {
  static func scan(info: NetworkInfo) async -> [LocalDevice] {
    guard let own = info.localIPv4, let mask = info.subnetMask else { return [] }
    let hosts = SubnetHostsHelper.hosts(address: own, mask: mask)
    await Task.detached { UDPSweepHelper.poke(hosts) }.value
    async let bonjour = BonjourBrowser.discover(for: .seconds(4))
    let alive = await HostLivenessProbe.liveHosts(among: hosts)
    let finds = await bonjour
    let inSubnet = Set(hosts)
    var macs: [String: [UInt8]] = [:]
    for entry in ARPTableReader.entries() where inSubnet.contains(entry.address) && macs[entry.address] == nil {
      macs[entry.address] = entry.mac
    }
    let macsByAddress = macs
    let ownAddresses = Set(InterfaceAddressReader.ipv4Addresses().map(\.address))
    let addresses = alive.union(macsByAddress.keys).union(finds.keys.filter { inSubnet.contains($0) })
    var devices = await withTaskGroup(of: LocalDevice.self) { group in
      for address in addresses {
        group.addTask {
          await device(address: address, mac: macsByAddress[address], find: finds[address], own: ownAddresses, router: info.router)
        }
      }
      return await group.reduce(into: []) { $0.append($1) }
    }
    devices.append(LocalDevice(address: own, macAddress: nil, hostName: nil, kind: .thisDevice, usesPrivateMAC: false))
    return devices.sorted { (IPv4Helper.number($0.address) ?? 0) < (IPv4Helper.number($1.address) ?? 0) }
  }

  private static func device(
    address: String, mac: [UInt8]?, find: BonjourFind?, own: Set<String>, router: String?
  ) async -> LocalDevice {
    async let name = DeviceNameResolver.name(for: address)
    async let rtsp = RouterProbe.answers(host: address, port: 554, timeout: 1, acceptsRefusal: false)
    return LocalDevice(
      address: address,
      macAddress: mac.map(MACAddressHelper.text),
      hostName: await name ?? find?.name,
      kind: DeviceClassifierHelper.kind(address: address, ownAddresses: own, router: router, rtspOpen: await rtsp, hint: find?.kind),
      usesPrivateMAC: mac.map(MACAddressHelper.isPrivate) ?? false
    )
  }
}
