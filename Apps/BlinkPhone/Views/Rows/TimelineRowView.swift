import BlinkCore
import SwiftUI

struct TimelineRowView: View {
  let row: TimelineRow
  var showsRail = false

  var body: some View {
    let kind = row.event.kind
    let tint = StatusEventTextHelper.tint(for: kind)
    HStack(alignment: .top, spacing: 14) {
      VStack(spacing: 0) {
        Image(systemName: StatusEventTextHelper.symbol(for: kind))
          .font(.subheadline.weight(.semibold))
          .foregroundStyle(tint)
          .frame(width: 36, height: 36)
          .background(tint.opacity(0.16), in: Circle())
        if showsRail {
          Rectangle().fill(Color.white.opacity(0.12)).frame(width: 2).frame(maxHeight: .infinity)
        }
      }
      VStack(alignment: .leading, spacing: 3) {
        HStack(alignment: .firstTextBaseline) {
          Text(StatusEventTextHelper.title(for: kind)).font(.body.weight(.semibold))
          Spacer(minLength: 8)
          if row.isOngoing {
            Text("Ongoing").font(.caption.weight(.bold)).foregroundStyle(tint)
          } else if let duration = row.duration {
            Text(DurationTextHelper.text(seconds: duration)).font(.footnote.monospacedDigit()).foregroundStyle(.secondary)
          }
        }
        if let detail = StatusEventTextHelper.detail(for: kind) {
          Text(detail).font(.footnote).foregroundStyle(.secondary)
        }
        Text(row.event.date, style: .time).font(.caption).foregroundStyle(.tertiary)
      }
      .padding(.bottom, showsRail ? 18 : 0)
    }
    .accessibilityElement(children: .combine)
  }
}
