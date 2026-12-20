import Foundation

public protocol ConnectivityProbe: Sendable {
  func probe(_ target: URL) async -> ProbeResult
}
