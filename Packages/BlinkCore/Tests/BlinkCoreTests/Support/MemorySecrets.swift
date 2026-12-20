import BlinkCore
import os

final class MemorySecrets: SecretStoring {
  private let storage = OSAllocatedUnfairLock(initialState: [String: String]())

  func read(_ key: String) -> String? { storage.withLock { $0[key] } }

  func write(_ value: String?, for key: String) throws {
    storage.withLock { $0[key] = value }
  }
}
