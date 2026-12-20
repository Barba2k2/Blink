import os

/// Resumes a checked continuation exactly once, then runs `cleanup`.
final class OneShot<Value: Sendable>: Sendable {
  private let continuation: OSAllocatedUnfairLock<CheckedContinuation<Value, Never>?>
  private let cleanup: @Sendable () -> Void

  init(_ continuation: CheckedContinuation<Value, Never>, cleanup: @escaping @Sendable () -> Void) {
    self.continuation = OSAllocatedUnfairLock(initialState: continuation)
    self.cleanup = cleanup
  }

  func finish(_ value: Value) {
    let pending = continuation.withLock { state -> CheckedContinuation<Value, Never>? in
      defer { state = nil }
      return state
    }
    guard let pending else { return }
    cleanup()
    pending.resume(returning: value)
  }
}
