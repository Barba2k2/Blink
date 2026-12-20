import Foundation
import Observation

@MainActor
@Observable
public final class NetworkInfoService {
  public private(set) var info: NetworkInfo?
  public private(set) var publicInfo: PublicNetworkInfo?
  public private(set) var publicLookupFailed = false
  public private(set) var isPublicLookupEnabled: Bool
  @ObservationIgnored private let defaults: UserDefaults

  public var report: String? {
    info.map { NetworkInfoReportHelper.report(info: $0, publicInfo: publicInfo) }
  }

  public init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
    isPublicLookupEnabled = defaults.bool(forKey: "publicLookupEnabled")
  }

  public func setPublicLookupEnabled(_ enabled: Bool) async {
    isPublicLookupEnabled = enabled
    defaults.set(enabled, forKey: "publicLookupEnabled")
    await refresh()
  }

  /// Local data only; cheap enough to call every minute.
  public func refreshLocal() async {
    info = NetworkInfoProvider.current(path: await PathSnapshotProvider.current())
  }

  public func refresh() async {
    await refreshLocal()
    guard isPublicLookupEnabled else {
      publicInfo = nil
      publicLookupFailed = false
      return
    }
    do {
      publicInfo = try await PublicNetworkLookup.fetch(timeout: 5)
      publicLookupFailed = false
    } catch {
      publicInfo = nil
      publicLookupFailed = true
    }
  }
}
