import SwiftUI

struct PairingStepRow: View {
  let number: Int
  let text: String

  var body: some View {
    HStack(spacing: 14) {
      Text("\(number)")
        .font(.subheadline.bold())
        .foregroundStyle(.white)
        .frame(width: 28, height: 28)
        .background(Color.blue, in: Circle())
      Text(text)
      Spacer(minLength: 0)
    }
    .accessibilityElement(children: .combine)
  }
}
