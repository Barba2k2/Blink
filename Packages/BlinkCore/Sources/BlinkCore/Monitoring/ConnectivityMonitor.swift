import Foundation
import Observation

@MainActor
@Observable
public final class ConnectivityMonitor {
  public private(set) var status: ConnectionStatus = .unknown
  public private(set) var outages: [Outage] = []
  public private(set) var lastRound: [ProbeResult] = []
  public private(set) var lastCheckedAt: Date?
  public private(set) var isHistoryAvailable: Bool
  public private(set) var reliabilityScore: Int?
  public private(set) var customResults: [ProbeResult] = []
  public let customEndpoints: CustomEndpointSettings

  @ObservationIgnored private var detector: OutageDetector
  @ObservationIgnored private var tracker: ObservationTracker
  @ObservationIgnored private var spans: [ObservationSpan] = []
  @ObservationIgnored private let probe: any ConnectivityProbe
  @ObservationIgnored private let configuration: MonitorConfiguration
  @ObservationIgnored private let store: OutageHistoryStore?
  @ObservationIgnored private var tasks: [Task<Void, Never>] = []

  public var onEvent: (@MainActor (DetectionEvent) -> Void)?

  public init(
    configuration: MonitorConfiguration = MonitorConfiguration(),
    probe: (any ConnectivityProbe)? = nil,
    store: OutageHistoryStore? = nil,
    customEndpoints: CustomEndpointSettings = CustomEndpointSettings()
  ) {
    self.customEndpoints = customEndpoints
    self.configuration = configuration
    self.probe = probe ?? HTTPSProbe(timeout: configuration.requestTimeout)
    detector = OutageDetector(failuresToConfirm: configuration.failuresToConfirmOutage)
    tracker = ObservationTracker(maxGap: configuration.maxObservationGap)
    self.store = store
    isHistoryAvailable = store != nil
    loadHistory()
  }

  public func start() {
    guard tasks.isEmpty else { return }
    tasks.append(Task { [weak self] in
      while !Task.isCancelled {
        await self?.checkNow()
        try? await Task.sleep(for: self?.configuration.interval ?? .seconds(15))
      }
    })
    tasks.append(Task { [weak self] in
      for await _ in NetworkPathChanges.stream() {
        await self?.checkNow()
      }
    })
  }

  public func stop() {
    tasks.forEach { $0.cancel() }
    tasks.removeAll()
  }

  public func checkNow() async {
    let round = await probeAll(configuration.controlTargets)
    customResults = await probeAll(customEndpoints.targets)
    apply(round: round)
  }

  private func probeAll(_ targets: [URL]) async -> [ProbeResult] {
    let probe = probe
    return await withTaskGroup(of: ProbeResult.self) { group in
      for target in targets {
        group.addTask { await probe.probe(target) }
      }
      var results: [ProbeResult] = []
      for await result in group { results.append(result) }
      return results
    }
  }

  private func apply(round: [ProbeResult]) {
    let now = Date()
    lastRound = round
    lastCheckedAt = now
    let event = detector.record(round: round, at: now)
    status = detector.status
    recordObservation(at: now)
    guard let event else { return }
    if case .recovered(let outage) = event {
      outages.insert(outage, at: 0)
      persist(outage)
    }
    onEvent?(event)
  }

  private func loadHistory() {
    guard let store else { return }
    do {
      outages = try store.fetchAll()
      spans = try store.fetchSpans(since: Date().addingTimeInterval(-configuration.reliabilityWindow))
      updateReliability(at: Date())
    } catch {
      isHistoryAvailable = false
    }
  }

  private func persist(_ outage: Outage) {
    guard let store else { return }
    do {
      try store.save(outage)
    } catch {
      isHistoryAvailable = false
    }
  }

  private func recordObservation(at now: Date) {
    let span = tracker.record(at: now)
    if let index = spans.lastIndex(where: { $0.id == span.id }) {
      spans[index] = span
    } else {
      spans.append(span)
    }
    if let store {
      do {
        try store.saveSpan(span)
      } catch {
        isHistoryAvailable = false
      }
    }
    updateReliability(at: now)
  }

  private func updateReliability(at now: Date) {
    var allOutages = outages
    if case .offline(let since) = status {
      allOutages.append(Outage(startedAt: since, endedAt: now))
    }
    let window = DateInterval(start: now.addingTimeInterval(-configuration.reliabilityWindow), end: now)
    reliabilityScore = ReliabilityCalculator.score(spans: spans, outages: allOutages, window: window)
  }
}
