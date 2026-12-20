import BlinkCore
import Foundation
import os

struct RecordingTransport: IntegrationTransport {
  let sent = OSAllocatedUnfairLock(initialState: [URLRequest]())
  let failing = OSAllocatedUnfairLock(initialState: false)

  func send(_ request: URLRequest) async throws {
    sent.withLock { $0.append(request) }
    if failing.withLock({ $0 }) { throw IntegrationError.badStatus(500) }
  }
}
