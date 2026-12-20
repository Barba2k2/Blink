import AppKit
import BlinkCore
import SwiftUI

struct NetworkInfoView: View {
  let service: NetworkInfoService

  var body: some View {
    DisclosureGroup("Network info") {
      VStack(alignment: .leading, spacing: 3) {
        if let info = service.info {
          NetworkInfoRowView(label: "Interface", value: info.interfaceName)
          NetworkInfoRowView(label: "Local IP", value: info.localIPv4)
          NetworkInfoRowView(label: "Mask", value: info.subnetMask)
          NetworkInfoRowView(label: "Router", value: info.router)
          NetworkInfoRowView(label: "DNS", value: info.dnsServers.isEmpty ? nil : info.dnsServers.joined(separator: ", "))
          NetworkInfoRowView(label: "VPN", value: info.isVPNLikelyActive ? "Likely active" : "Not detected")
        }
        if let publicInfo = service.publicInfo {
          NetworkInfoRowView(label: "Public IP", value: publicInfo.address)
          NetworkInfoRowView(label: "Provider", value: publicInfo.org)
          NetworkInfoRowView(label: "Country", value: publicInfo.country)
        }
        Toggle(
          "Look up public IP and provider (asks ipinfo.io)",
          isOn: Binding(get: { service.isPublicLookupEnabled }, set: { enabled in Task { await service.setPublicLookupEnabled(enabled) } })
        )
        .font(.caption2)
        if service.publicLookupFailed {
          Text("Public lookup failed.")
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
        Button("Copy report") {
          if let report = service.report {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(report, forType: .string)
          }
        }
        .font(.caption)
      }
    }
    .font(.caption)
    .task { await service.refresh() }
  }
}
