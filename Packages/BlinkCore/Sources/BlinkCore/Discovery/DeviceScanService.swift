import Foundation
import Observation

@MainActor
@Observable
public final class DeviceScanService {
  public private(set) var devices: [LocalDevice] = []
  public private(set) var isScanning = false
  public private(set) var lastScanAt: Date?

  public init() {}

  /// On demand only: a scan sends a packet to every address in the subnet.
  public func scan(info: NetworkInfo?) async {
    guard !isScanning, let info else { return }
    isScanning = true
    devices = await DeviceScanner.scan(info: info)
    lastScanAt = .now
    isScanning = false
  }
}
