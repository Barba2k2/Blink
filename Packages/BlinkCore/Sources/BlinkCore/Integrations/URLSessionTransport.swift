import Foundation

public struct URLSessionTransport: IntegrationTransport {
  public init() {}

  public func send(_ request: URLRequest) async throws {
    let (_, response) = try await URLSession.shared.data(for: request)
    if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
      throw IntegrationError.badStatus(http.statusCode)
    }
  }
}
