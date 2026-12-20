import BlinkCore
import Foundation
import os

struct FakeProbe: ConnectivityProbe {
  let isUp = OSAllocatedUnfairLock(initialState: true)
  let downHosts = OSAllocatedUnfairLock(initialState: Set<String>())

  func probe(_ target: URL) async -> ProbeResult {
    let hostIsDown = downHosts.withLock { $0.contains(target.host() ?? "") }
    return ProbeResult(target: target, succeeded: isUp.withLock { $0 } && !hostIsDown, finishedAt: Date())
  }
}
