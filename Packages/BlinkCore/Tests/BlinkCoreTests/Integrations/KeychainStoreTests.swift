import Foundation
import Testing
@testable import BlinkCore

@Suite struct KeychainStoreTests {
  @Test func writesReadsAndDeletes() throws {
    let store = KeychainStore(service: "app.blink.tests.\(UUID().uuidString)")
    try store.write("secret-value", for: "field")
    #expect(store.read("field") == "secret-value")
    try store.write(nil, for: "field")
    #expect(store.read("field") == nil)
  }
}
