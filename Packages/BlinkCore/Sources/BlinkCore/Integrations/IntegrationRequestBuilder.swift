import Foundation

public enum IntegrationRequestBuilder {
  /// One request per configured integration. Unset or non-https destinations are skipped.
  public static func requests(for outage: Outage, values: IntegrationValues) -> [(IntegrationKind, URLRequest)] {
    let message = AlertMessageHelper.message(for: .recovered(outage))
    var result: [(IntegrationKind, URLRequest)] = []
    if let url = CustomEndpointValidator.httpsURL(from: values.ntfyURL) {
      result.append((.ntfy, ntfy(url: url, message: message)))
    }
    if let url = CustomEndpointValidator.httpsURL(from: values.webhookURL) {
      result.append((.webhook, webhook(url: url, outage: outage)))
    }
    if !values.pushoverUser.isEmpty, !values.pushoverToken.isEmpty {
      result.append((.pushover, pushover(user: values.pushoverUser, token: values.pushoverToken, message: message)))
    }
    return result
  }

  private static func ntfy(url: URL, message: AlertMessage) -> URLRequest {
    var request = baseRequest(url: url)
    request.setValue(message.title, forHTTPHeaderField: "Title")
    request.httpBody = Data(message.body.utf8)
    return request
  }

  private static func webhook(url: URL, outage: Outage) -> URLRequest {
    var request = baseRequest(url: url)
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .iso8601
    let payload = WebhookPayload(
      event: "connection_restored",
      startedAt: outage.startedAt,
      endedAt: outage.endedAt,
      durationSeconds: Int(outage.duration.rounded())
    )
    request.httpBody = try? encoder.encode(payload)
    return request
  }

  private static func pushover(user: String, token: String, message: AlertMessage) -> URLRequest {
    var request = baseRequest(url: URL(string: "https://api.pushover.net/1/messages.json")!)
    request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
    var components = URLComponents()
    components.queryItems = [
      URLQueryItem(name: "token", value: token),
      URLQueryItem(name: "user", value: user),
      URLQueryItem(name: "title", value: message.title),
      URLQueryItem(name: "message", value: message.body)
    ]
    request.httpBody = Data((components.percentEncodedQuery ?? "").utf8)
    return request
  }

  private static func baseRequest(url: URL) -> URLRequest {
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.timeoutInterval = 10
    return request
  }
}
