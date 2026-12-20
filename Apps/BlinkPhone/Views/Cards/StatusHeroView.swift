import BlinkCore
import SwiftUI

struct StatusHeroView: View {
  let appearance: LinkAppearance
  let since: Date?
  let isSearching: Bool
  @State private var pulse = false

  var body: some View {
    VStack(spacing: 14) {
      ZStack {
        Circle().fill(appearance.tint.opacity(0.08)).frame(width: 230, height: 230).scaleEffect(pulse ? 1.04 : 0.9)
        Circle().fill(appearance.tint.opacity(0.14)).frame(width: 176, height: 176).scaleEffect(pulse ? 1.02 : 0.94)
        Circle()
          .fill(LinearGradient(colors: [appearance.tint, appearance.tint.opacity(0.65)], startPoint: .top, endPoint: .bottom))
          .frame(width: 122, height: 122)
          .shadow(color: appearance.tint.opacity(0.55), radius: 26)
        Image(systemName: appearance.symbol)
          .font(.system(size: 52, weight: .semibold))
          .foregroundStyle(.white)
          .symbolEffect(.pulse, isActive: isSearching)
      }
      .frame(height: 230)
      Text(appearance.title)
        .font(.system(size: 34, weight: .bold, design: .rounded))
        .multilineTextAlignment(.center)
      Text(appearance.detail)
        .font(.subheadline)
        .foregroundStyle(.secondary)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 24)
      if let since {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
          HStack(spacing: 6) {
            Text("Since")
            Text(since, style: .time)
            Text("·")
            Text(DurationTextHelper.text(seconds: max(0, timeline.date.timeIntervalSince(since)))).monospacedDigit()
          }
          .font(.footnote.weight(.semibold))
          .padding(.horizontal, 14)
          .padding(.vertical, 7)
          .background(appearance.tint.opacity(0.16), in: Capsule())
          .foregroundStyle(appearance.tint)
        }
      }
    }
    .frame(maxWidth: .infinity)
    .onAppear { withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) { pulse = true } }
    .accessibilityElement(children: .combine)
  }
}
