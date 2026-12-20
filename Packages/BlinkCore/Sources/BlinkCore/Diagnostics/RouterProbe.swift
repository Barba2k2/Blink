import Foundation
import Network

/// Without raw sockets there is no ICMP ping. A router counts as reachable when a
/// TCP connect succeeds or is actively refused: either way something answered.
enum RouterProbe {
  static func isReachable(host: String, timeout: TimeInterval) async -> Bool {
    let ports: [NWEndpoint.Port] = [.http, .https, 53]
    return await withTaskGroup(of: Bool.self) { group in
      for port in ports {
        group.addTask { await answers(host: host, port: port, timeout: timeout) }
      }
      for await reachable in group where reachable { return true }
      return false
    }
  }

  static func answers(host: String, port: NWEndpoint.Port, timeout: TimeInterval, acceptsRefusal: Bool = true) async -> Bool {
    await withCheckedContinuation { continuation in
      let queue = DispatchQueue(label: "blink.router-probe")
      let connection = NWConnection(host: NWEndpoint.Host(host), port: port, using: .tcp)
      let result = OneShot<Bool>(continuation) { connection.cancel() }
      connection.stateUpdateHandler = { state in
        switch state {
        case .ready: result.finish(true)
        case .waiting(let error): if acceptsRefusal, isRefusal(error) { result.finish(true) }
        case .failed(let error): result.finish(acceptsRefusal && isRefusal(error))
        default: break
        }
      }
      connection.start(queue: queue)
      queue.asyncAfter(deadline: .now() + timeout) { result.finish(false) }
    }
  }

  private static func isRefusal(_ error: NWError) -> Bool {
    if case .posix(let code) = error { return code == .ECONNREFUSED }
    return false
  }
}
