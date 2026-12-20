import BlinkCore
import SwiftUI

struct PairingEntryView: View {
  let onPaired: (String) -> Void
  @State private var entered = ""

  var body: some View {
    VStack(spacing: 16) {
      Image(systemName: "wifi")
        .font(.largeTitle)
      Text("Pair with your Mac")
        .font(.headline)
      Text("Open Blink on your Mac, choose Pair iPhone and type the 8-digit code.")
        .multilineTextAlignment(.center)
        .foregroundStyle(.secondary)
      TextField("Code", text: $entered)
        .keyboardType(.numberPad)
        .textFieldStyle(.roundedBorder)
        .font(.title3.monospacedDigit())
        .multilineTextAlignment(.center)
        .frame(maxWidth: 200)
      Button("Pair") { onPaired(entered) }
        .buttonStyle(.borderedProminent)
        .disabled(!PairingCodeHelper.isValid(entered))
    }
    .padding()
  }
}
