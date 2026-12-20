import BlinkCore
import SwiftUI

struct HistoryTab: View {
  let session: PhoneSession
  @State private var confirmingClear = false

  var body: some View {
    NavigationStack {
      let days = StatusTimelineHelper.days(StatusTimelineHelper.rows(session.events.events))
      Group {
        if days.isEmpty {
          ContentUnavailableView(
            "No events yet", systemImage: "clock",
            description: Text("Changes in your Mac's connection will show up here.")
          )
        } else {
          List(days) { day in
            Section {
              ForEach(day.rows) { TimelineRowView(row: $0).listRowBackground(Color.white.opacity(0.07)) }
            } header: {
              Text(day.day, format: .dateTime.weekday(.wide).day().month(.wide))
            }
          }
        }
      }
      .scrollContentBackground(.hidden)
      .scrollIndicators(.hidden)
      .navigationTitle("History")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        if !days.isEmpty {
          Button("Clear", role: .destructive) { confirmingClear = true }
        }
      }
      .confirmationDialog("Clear history", isPresented: $confirmingClear, titleVisibility: .visible) {
        Button("Clear history", role: .destructive) { session.events.clear() }
      } message: {
        Text("This removes every recorded event from this iPhone.")
      }
    }
  }
}
