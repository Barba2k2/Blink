import BlinkCore
import SwiftUI

struct PairingView: View {
  let service: PairingService

  var body: some View {
    DisclosureGroup("Pair iPhone") {
      VStack(alignment: .leading, spacing: 4) {
        if let code = service.code, service.isActive {
          Text("Enter this code in Blink on your iPhone:")
            .font(.caption2)
            .foregroundStyle(.secondary)
          Text(code)
            .font(.title3.monospacedDigit())
            .textSelection(.enabled)
          CopyCodeButtonView(code: code)
        } else if service.failed {
          Text("Could not start the local channel.")
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
        Button("New code (unpairs iPhones)") { Task { await service.regenerate() } }
          .font(.caption)
      }
    }
    .font(.caption)
  }
}
