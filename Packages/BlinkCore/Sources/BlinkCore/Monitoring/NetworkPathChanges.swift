import Foundation
import Network

enum NetworkPathChanges {
  static func stream() -> AsyncStream<Void> {
    AsyncStream { continuation in
      let monitor = NWPathMonitor()
      monitor.pathUpdateHandler = { _ in continuation.yield() }
      continuation.onTermination = { _ in monitor.cancel() }
      monitor.start(queue: DispatchQueue(label: "blink.path-monitor"))
    }
  }
}
