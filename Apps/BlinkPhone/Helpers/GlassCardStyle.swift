import SwiftUI

struct GlassCardStyle: ViewModifier {
  func body(content: Content) -> some View {
    content
      .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
      .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).strokeBorder(Color.white.opacity(0.09), lineWidth: 1))
  }
}

extension View {
  func glassCard() -> some View { modifier(GlassCardStyle()) }
}
