import Foundation

public struct HTTPSProbe: ConnectivityProbe {
  private let session: URLSession

  public init(timeout: TimeInterval) {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.timeoutIntervalForRequest = timeout
    configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
    session = URLSession(configuration: configuration)
  }

  public func probe(_ target: URL) async -> ProbeResult {
    var succeeded = false
    do {
      let (_, response) = try await session.data(from: target)
      if let http = response as? HTTPURLResponse {
        succeeded = (200..<300).contains(http.statusCode)
      }
    } catch {
      succeeded = false
    }
    return ProbeResult(target: target, succeeded: succeeded, finishedAt: Date())
  }
}
