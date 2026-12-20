import Observation

@MainActor
@Observable
public final class IntegrationSettings {
  public private(set) var values = IntegrationValues()
  public private(set) var lastSaveFailed = false
  @ObservationIgnored private let secrets: any SecretStoring

  public init(secrets: any SecretStoring = KeychainStore()) {
    self.secrets = secrets
    for field in IntegrationField.allCases {
      assign(secrets.read(field.rawValue) ?? "", to: field)
    }
  }

  public func value(_ field: IntegrationField) -> String {
    switch field {
    case .ntfyURL: values.ntfyURL
    case .webhookURL: values.webhookURL
    case .pushoverUser: values.pushoverUser
    case .pushoverToken: values.pushoverToken
    }
  }

  public func set(_ text: String, for field: IntegrationField) {
    assign(text, to: field)
    do {
      try secrets.write(text, for: field.rawValue)
      lastSaveFailed = false
    } catch {
      lastSaveFailed = true
    }
  }

  private func assign(_ text: String, to field: IntegrationField) {
    switch field {
    case .ntfyURL: values.ntfyURL = text
    case .webhookURL: values.webhookURL = text
    case .pushoverUser: values.pushoverUser = text
    case .pushoverToken: values.pushoverToken = text
    }
  }
}
