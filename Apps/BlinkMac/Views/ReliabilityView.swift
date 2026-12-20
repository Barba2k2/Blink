import SwiftUI

struct ReliabilityView: View {
  let score: Int?

  var body: some View {
    HStack {
      Text("Reliability (30 days)")
      Spacer()
      Text(score.map(String.init) ?? "No data")
        .bold()
    }
    .font(.caption)
  }
}
