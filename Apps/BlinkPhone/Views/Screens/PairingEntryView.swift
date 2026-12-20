import BlinkCore
import SwiftUI

struct PairingEntryView: View {
  let onPaired: (String) -> Void
  @State private var entered = ""
  @FocusState private var focused: Bool

  var body: some View {
    VStack(spacing: 16) {
      Spacer(minLength: 0)
      Image(systemName: "wifi")
        .font(.system(size: 30, weight: .semibold))
        .foregroundStyle(.white)
        .frame(width: 64, height: 64)
        .background(LinearGradient(colors: [.blue, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing), in: Circle())
        .shadow(color: .blue.opacity(0.5), radius: 16)
      VStack(spacing: 8) {
        Text("Pair with your Mac").font(.title.bold())
        Text("Both devices must be on the same Wi-Fi network.")
          .foregroundStyle(.secondary)
          .multilineTextAlignment(.center)
          .fixedSize(horizontal: false, vertical: true)
      }
      VStack(alignment: .leading, spacing: 10) {
        PairingStepRow(number: 1, text: String(localized: "Open Blink on your Mac"))
        PairingStepRow(number: 2, text: String(localized: "Choose Pair iPhone from the menu"))
        PairingStepRow(number: 3, text: String(localized: "Type the 8-digit code below"))
      }
      .padding(16)
      .frame(maxWidth: .infinity, alignment: .leading)
      .glassCard()
      CodeBoxesView(code: $entered, focused: $focused)
      Button { onPaired(entered) } label: {
        Text("Pair").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 6)
      }
      .buttonStyle(.borderedProminent)
      .controlSize(.large)
      .disabled(!PairingCodeHelper.isValid(entered))
      Spacer(minLength: 0)
    }
    .padding(.horizontal, 20)
    .background(alignment: .top) {
      LinearGradient(colors: [Color.blue.opacity(0.28), .clear], startPoint: .top, endPoint: .bottom).frame(height: 420).ignoresSafeArea()
    }
    .contentShape(Rectangle())
    .onTapGesture { focused = false }
  }
}
