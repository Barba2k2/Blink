import Foundation

/// The ARP cache is empty for apps without Local Network access, so hosts are also
/// found by TCP: any answer or refusal on a common port means something is there.
/// Hosts that drop every packet stay invisible this way.
enum HostLivenessProbe {
  static let ports: [UInt16] = [80, 443, 22, 445, 53, 554, 7000, 8080, 62078]
  static let batchSize = 32

  static func liveHosts(among hosts: [String]) async -> Set<String> {
    var found = Set<String>()
    for start in stride(from: 0, to: hosts.count, by: batchSize) {
      let batch = hosts[start..<min(start + batchSize, hosts.count)]
      await withTaskGroup(of: String?.self) { group in
        for host in batch {
          group.addTask { await isAlive(host) ? host : nil }
        }
        for await host in group { if let host { found.insert(host) } }
      }
    }
    return found
  }

  static func isAlive(_ host: String) async -> Bool {
    await withTaskGroup(of: Bool.self) { group in
      for port in ports {
        group.addTask { await RouterProbe.answers(host: host, port: .init(rawValue: port) ?? .http, timeout: 1) }
      }
      for await alive in group where alive {
        group.cancelAll()
        return true
      }
      return false
    }
  }
}
