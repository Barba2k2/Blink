import BlinkCore
import SwiftUI

struct DeviceListView: View {
  let service: DeviceScanService
  let info: NetworkInfo?

  var body: some View {
    DisclosureGroup("Devices on this network") {
      VStack(alignment: .leading, spacing: 4) {
        Button(service.isScanning ? "Scanning…" : "Scan network") {
          Task { await service.scan(info: info) }
        }
        .disabled(service.isScanning || info?.localIPv4 == nil)
        .font(.caption)
        ForEach(service.devices) { DeviceRowView(device: $0) }
        if let date = service.lastScanAt {
          Text("Scanned \(date.formatted(date: .omitted, time: .shortened)). Devices that ignore all connections may not appear.")
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
      }
    }
    .font(.caption)
  }
}
