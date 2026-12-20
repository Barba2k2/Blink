import SwiftUI

struct NetworkInfoRowView: View {
  let label: String
  let value: String?

  var body: some View {
    HStack {
      Text(label)
        .foregroundStyle(.secondary)
      Spacer()
      Text(value ?? "unknown")
        .textSelection(.enabled)
    }
    .font(.caption2)
  }
}
