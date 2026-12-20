import BlinkCore
import SwiftUI

struct StatusTab: View {
  let session: PhoneSession

  var body: some View {
    let appearance = LinkAppearanceHelper.appearance(for: session.link)
    let summary = StatusTimelineHelper.summary(session.events.events)
    NavigationStack {
      ScrollView {
        VStack(spacing: 20) {
          StatusHeroView(appearance: appearance, since: session.since, isSearching: session.link == .searching)
          UptimeCard(days: UptimeHelper.days(session.events.events))
          HStack(spacing: 14) {
            StatTile(
              symbol: "exclamationmark.triangle.fill", tint: .orange, value: "\(summary.outageCount)",
              label: String(localized: "Outages")
            )
            StatTile(
              symbol: "timer", tint: .red,
              value: summary.outageCount == 0 ? "0" : DurationTextHelper.text(seconds: summary.totalSeconds),
              label: String(localized: "Downtime")
            )
          }
          RecentActivityCard(rows: Array(StatusTimelineHelper.rows(session.events.events).prefix(3)))
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 24)
      }
      .background(alignment: .top) {
        LinearGradient(colors: [appearance.tint.opacity(0.32), .clear], startPoint: .top, endPoint: .bottom)
          .frame(height: 460)
          .ignoresSafeArea()
          .animation(.easeInOut(duration: 0.6), value: session.link)
      }
      .scrollContentBackground(.hidden)
      .scrollIndicators(.hidden)
      .navigationTitle("Blink")
      .navigationBarTitleDisplayMode(.inline)
    }
  }
}
