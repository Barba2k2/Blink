import SwiftUI

struct ThemePickerView: View {
  @Binding var choice: ThemeChoice

  var body: some View {
    Picker("Theme", selection: $choice) {
      ForEach(ThemeChoice.allCases) { Text($0.title).tag($0) }
    }
    .pickerStyle(.segmented)
    .font(.caption)
  }
}
