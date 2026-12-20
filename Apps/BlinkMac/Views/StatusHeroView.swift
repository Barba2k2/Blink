import BlinkCore
import SwiftUI

struct StatusHeroView: View {
  let status: ConnectionStatus
  let lastCheckedAt: Date?

  var body: some View {
    let tint = StatusTintHelper.tint(for: status)
    VStack(spacing: 8) {
      ZStack {
        Circle().fill(tint.opacity(0.16)).frame(width: 96, height: 96)
        Circle()
          .fill(LinearGradient(colors: [tint, tint.opacity(0.65)], startPoint: .top, endPoint: .bottom))
          .frame(width: 66, height: 66)
          .shadow(color: tint.opacity(0.55), radius: 14)
        Image(systemName: StatusSymbolHelper.symbolName(for: status))
          .font(.system(size: 28, weight: .semibold))
          .foregroundStyle(.white)
      }
      Text(StatusTextHelper.title(for: status))
        .font(.system(size: 20, weight: .bold, design: .rounded))
      if let lastCheckedAt {
        Text("Last check \(lastCheckedAt.formatted(date: .omitted, time: .standard))")
          .font(.caption.weight(.semibold))
          .padding(.horizontal, 10)
          .padding(.vertical, 4)
          .background(tint.opacity(0.16), in: Capsule())
          .foregroundStyle(tint)
      }
    }
    .frame(maxWidth: .infinity)
    .padding(.top, 4)
    .accessibilityElement(children: .combine)
  }
}
