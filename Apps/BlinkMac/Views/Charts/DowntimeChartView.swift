import BlinkCore
import Charts
import SwiftUI

struct DowntimeChartView: View {
  let outages: [Outage]

  var body: some View {
    let totals = DailyDowntimeHelper.totals(outages: outages)
    Chart(totals) { entry in
      BarMark(x: .value("Day", entry.day, unit: .day), y: .value("Minutes down", entry.seconds / 60))
        .foregroundStyle(.red)
    }
    .chartXAxis { AxisMarks(values: .stride(by: .day, count: 7)) { _ in AxisValueLabel(format: .dateTime.day().month(.defaultDigits)) } }
    .frame(height: 70)
    .accessibilityLabel("Minutes without internet per day, last 30 days")
  }
}
