import BlinkCore
import SwiftUI

struct CustomEndpointsView: View {
  let settings: CustomEndpointSettings
  let results: [ProbeResult]

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text("Custom endpoints")
        .font(.subheadline.bold())
      ForEach(0..<2, id: \.self) { index in
        TextField(
          "https://api.example.com/health",
          text: Binding(get: { settings.texts[index] }, set: { settings.setText($0, at: index) })
        )
        .textFieldStyle(.roundedBorder)
        .font(.caption)
        if let result = results.first(where: { $0.target.absoluteString == settings.texts[index].trimmingCharacters(in: .whitespaces) }) {
          Label(result.succeeded ? "Responding" : "Not responding", systemImage: result.succeeded ? "checkmark.circle" : "xmark.circle")
            .font(.caption2)
        }
      }
      Text("HTTPS only. A failing endpoint never marks your connection as down.")
        .font(.caption2)
        .foregroundStyle(.secondary)
    }
  }
}
