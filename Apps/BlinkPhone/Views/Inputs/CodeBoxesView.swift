import BlinkCore
import SwiftUI

/// Eight digit boxes driven by one hidden number field.
struct CodeBoxesView: View {
  @Binding var code: String
  var focused: FocusState<Bool>.Binding

  var body: some View {
    ZStack {
      HStack(spacing: 6) {
        ForEach(0..<PairingCodeHelper.length, id: \.self) { index in
          let digits = Array(code)
          let isCurrent = focused.wrappedValue && index == min(digits.count, PairingCodeHelper.length - 1)
          Text(index < digits.count ? String(digits[index]) : "")
            .font(.system(size: 26, weight: .semibold, design: .rounded))
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
              RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(isCurrent ? Color.blue : Color.white.opacity(0.08), lineWidth: isCurrent ? 2 : 1)
            )
        }
      }
      .onTapGesture { focused.wrappedValue = true }
      TextField("Code", text: $code)
        .keyboardType(.numberPad)
        .focused(focused)
        .opacity(0.011)
        .accessibilityLabel("Code")
    }
    .onChange(of: code) { _, new in
      let digits = String(new.filter { $0.isASCII && $0.isNumber }.prefix(PairingCodeHelper.length))
      if digits != new { code = digits }
    }
  }
}
