import SwiftUI

struct StatTile: View {
  let symbol: String
  let tint: Color
  let value: String
  let label: String

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      Image(systemName: symbol)
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(tint)
        .frame(width: 34, height: 34)
        .background(tint.opacity(0.16), in: Circle())
      Text(value)
        .font(.system(size: 24, weight: .bold, design: .rounded))
        .monospacedDigit()
        .minimumScaleFactor(0.6)
        .lineLimit(1)
      Text(label).font(.footnote).foregroundStyle(.secondary)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(18)
    .glassCard()
    .accessibilityElement(children: .combine)
  }
}
