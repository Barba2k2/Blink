import Foundation
import Observation

@MainActor
@Observable
public final class SpeedTestService {
  public private(set) var results: [SpeedTestResult] = []
  public private(set) var phase: SpeedTestPhase = .idle
  public private(set) var lastRunFailed = false
  public private(set) var schedule: SpeedTestSchedule
  @ObservationIgnored private let store: SpeedTestStore?
  @ObservationIgnored private let runner: SpeedTestRunner
  @ObservationIgnored private let defaults: UserDefaults

  public var isRunning: Bool { phase != .idle }
  public var averages7Days: SpeedAverages? { SpeedStatistics.averages(of: results, lastDays: 7, now: Date()) }
  public var averages30Days: SpeedAverages? { SpeedStatistics.averages(of: results, lastDays: 30, now: Date()) }

  public init(store: SpeedTestStore?, runner: SpeedTestRunner = SpeedTestRunner(), defaults: UserDefaults = .standard) {
    self.store = store
    self.runner = runner
    self.defaults = defaults
    schedule = SpeedTestSchedule(rawValue: defaults.string(forKey: "speedTestSchedule") ?? "") ?? .manual
    results = (try? store?.fetchAll()) ?? []
  }

  public func setSchedule(_ schedule: SpeedTestSchedule) {
    self.schedule = schedule
    defaults.set(schedule.rawValue, forKey: "speedTestSchedule")
  }

  public func run(trigger: SpeedTrigger, viaVPN: Bool) async {
    guard !isRunning else { return }
    phase = .measuringLatency
    defer { phase = .idle }
    do {
      let sample = try await runner.run { [weak self] phase in
        self?.phase = phase
      }
      let result = SpeedTestResult(
        date: Date(), downloadMbps: sample.downloadMbps, uploadMbps: sample.uploadMbps,
        idleLatencyMs: sample.idleLatencyMs, loadedLatencyMs: sample.loadedLatencyMs,
        trigger: trigger, viaVPN: viaVPN
      )
      results.insert(result, at: 0)
      try store?.save(result)
      lastRunFailed = false
    } catch {
      lastRunFailed = true
    }
  }

  public func runIfDue(isOnline: Bool, viaVPN: Bool, now: Date = Date()) async {
    guard isOnline, !isRunning else { return }
    let lastScheduled = results.first { $0.trigger == .scheduled }?.date
    guard schedule.isDue(lastScheduledRun: lastScheduled, now: now) else { return }
    await run(trigger: .scheduled, viaVPN: viaVPN)
  }
}
