import Foundation

enum PublicNetworkLookup {
  static func fetch(timeout: TimeInterval) async throws -> PublicNetworkInfo {
    var request = URLRequest(url: URL(string: "https://ipinfo.io/json")!)
    request.timeoutInterval = timeout
    let (data, _) = try await URLSession.shared.data(for: request)
    return try JSONDecoder().decode(PublicNetworkInfo.self, from: data)
  }
}
