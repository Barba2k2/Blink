import Observation

@MainActor
@Observable
public final class IntegrationDispatcher {
  public private(set) var failedKinds: Set<IntegrationKind> = []
  @ObservationIgnored private let settings: IntegrationSettings
  @ObservationIgnored private let transport: any IntegrationTransport

  public init(settings: IntegrationSettings, transport: any IntegrationTransport = URLSessionTransport()) {
    self.settings = settings
    self.transport = transport
  }

  /// Only the return notice goes out, as the PRD asks.
  public func notify(_ event: DetectionEvent) async {
    guard case .recovered(let outage) = event else { return }
    for (kind, request) in IntegrationRequestBuilder.requests(for: outage, values: settings.values) {
      do {
        try await transport.send(request)
        failedKinds.remove(kind)
      } catch {
        failedKinds.insert(kind)
      }
    }
  }
}
