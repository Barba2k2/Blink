import Foundation

public protocol IntegrationTransport: Sendable {
  func send(_ request: URLRequest) async throws
}
