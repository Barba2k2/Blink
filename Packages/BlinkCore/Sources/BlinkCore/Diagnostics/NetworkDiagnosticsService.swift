import Foundation
import Observation

@MainActor
@Observable
public final class NetworkDiagnosticsService {
  public private(set) var lastDiagnosis: Diagnosis?
  public private(set) var lastRunAt: Date?
  public private(set) var isRunning = false

  public init() {}

  public func run(internetReachable: Bool) async {
    guard !isRunning else { return }
    isRunning = true
    defer { isRunning = false }
    let path = await PathSnapshotProvider.current()
    var routerReachable: Bool?
    if path.isSatisfied, let gateway = path.gatewayHost {
      routerReachable = await RouterProbe.isReachable(host: gateway, timeout: 2)
    }
    lastDiagnosis = DiagnosisEngine.diagnose(path: path, routerReachable: routerReachable, internetReachable: internetReachable)
    lastRunAt = Date()
  }
}
