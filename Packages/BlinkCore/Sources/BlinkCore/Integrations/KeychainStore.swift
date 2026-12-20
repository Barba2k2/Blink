import Foundation
import Security

public struct KeychainStore: SecretStoring {
  private let service: String

  public init(service: String = "app.blink.integrations") {
    self.service = service
  }

  public func read(_ key: String) -> String? {
    var query = baseQuery(for: key)
    query[kSecReturnData as String] = true
    query[kSecMatchLimit as String] = kSecMatchLimitOne
    var item: CFTypeRef?
    guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess, let data = item as? Data else { return nil }
    return String(data: data, encoding: .utf8)
  }

  public func write(_ value: String?, for key: String) throws {
    SecItemDelete(baseQuery(for: key) as CFDictionary)
    guard let value, !value.isEmpty else { return }
    var query = baseQuery(for: key)
    query[kSecValueData as String] = Data(value.utf8)
    let status = SecItemAdd(query as CFDictionary, nil)
    guard status == errSecSuccess else { throw IntegrationError.keychain(status) }
  }

  private func baseQuery(for key: String) -> [String: Any] {
    [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: key]
  }
}
