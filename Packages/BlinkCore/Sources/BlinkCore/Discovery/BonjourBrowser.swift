import Foundation
import Network
import os

/// Browses common Bonjour services and resolves each to an IPv4 address by connecting to it.
enum BonjourBrowser {
  static func discover(for duration: Duration) async -> [String: BonjourFind] {
    let found = OSAllocatedUnfairLock(initialState: [String: BonjourFind]())
    let seen = OSAllocatedUnfairLock(initialState: Set<NWEndpoint>())
    let queue = DispatchQueue(label: "blink.bonjour")
    let browsers = BonjourServiceHelper.serviceTypes.map { type -> NWBrowser in
      let browser = NWBrowser(for: .bonjour(type: type, domain: nil), using: .tcp)
      browser.browseResultsChangedHandler = { results, _ in
        for result in results {
          guard case .service(let name, _, _, _) = result.endpoint, seen.withLock({ $0.insert(result.endpoint).inserted }) else { continue }
          resolve(result.endpoint, queue: queue) { address in
            let kind = BonjourServiceHelper.kinds[type] ?? .unknown
            found.withLock { finds in
              let current = finds[address]
              finds[address] = BonjourFind(
                name: current?.name ?? name, kind: BonjourServiceHelper.merged(current?.kind ?? .unknown, with: kind)
              )
            }
          }
        }
      }
      browser.start(queue: queue)
      return browser
    }
    try? await Task.sleep(for: duration)
    browsers.forEach { $0.cancel() }
    return found.withLock { $0 }
  }

  private static func resolve(_ endpoint: NWEndpoint, queue: DispatchQueue, completion: @escaping @Sendable (String) -> Void) {
    let connection = NWConnection(to: endpoint, using: .tcp)
    connection.stateUpdateHandler = { state in
      switch state {
      case .ready:
        if case .hostPort(let host, _)? = connection.currentPath?.remoteEndpoint, case .ipv4(let address) = host {
          completion(BonjourServiceHelper.cleanAddress("\(address)"))
        }
        connection.cancel()
      case .failed: connection.cancel()
      default: break
      }
    }
    connection.start(queue: queue)
    queue.asyncAfter(deadline: .now() + 3) { connection.cancel() }
  }
}
