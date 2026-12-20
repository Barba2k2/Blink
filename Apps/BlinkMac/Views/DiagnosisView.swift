import BlinkCore
import SwiftUI

struct DiagnosisView: View {
  let diagnostics: NetworkDiagnosticsService
  let onRun: () -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text("Network diagnosis")
        .font(.subheadline.bold())
      if let diagnosis = diagnostics.lastDiagnosis {
        let text = DiagnosisTextHelper.text(for: diagnosis)
        Text(text.title)
          .font(.caption.bold())
        Text(text.detail)
          .font(.caption)
          .foregroundStyle(.secondary)
      } else {
        Text("Not run yet.")
          .font(.caption)
          .foregroundStyle(.secondary)
      }
      Button(diagnostics.isRunning ? "Diagnosing…" : "Diagnose now", action: onRun)
        .font(.caption)
        .disabled(diagnostics.isRunning)
    }
  }
}
