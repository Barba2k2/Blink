import AppKit
import SwiftUI

struct CopyCodeButtonView: View {
  let code: String
  @State private var copied = false

  var body: some View {
    Button {
      NSPasteboard.general.clearContents()
      NSPasteboard.general.setString(code, forType: .string)
      copied = true
    } label: {
      Label(copied ? "Copied" : "Copy code", systemImage: copied ? "checkmark" : "doc.on.doc")
    }
    .font(.caption)
    .task(id: copied) {
      guard copied else { return }
      try? await Task.sleep(for: .seconds(2))
      copied = false
    }
  }
}
