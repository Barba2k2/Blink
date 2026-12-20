import BlinkCore
import SwiftUI

struct DeviceRowView: View {
  let device: LocalDevice

  var body: some View {
    VStack(alignment: .leading, spacing: 1) {
      Text(device.hostName ?? device.address)
      Text(details)
        .font(.caption2)
        .foregroundStyle(.secondary)
    }
  }

  private var details: String {
    [
      device.hostName == nil ? nil : device.address,
      device.macAddress,
      device.usesPrivateMAC ? "private address" : nil,
      DeviceKindTextHelper.label(for: device.kind)
    ]
    .compactMap { $0 }.joined(separator: " · ")
  }
}
