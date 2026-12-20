import BlinkCore
import SwiftUI

struct IntegrationFieldView: View {
  let settings: IntegrationSettings
  let field: IntegrationField
  let label: String
  let isSecret: Bool

  var body: some View {
    let binding = Binding(get: { settings.value(field) }, set: { settings.set($0, for: field) })
    if isSecret {
      SecureField(label, text: binding)
        .textFieldStyle(.roundedBorder)
        .font(.caption)
    } else {
      TextField(label, text: binding)
        .textFieldStyle(.roundedBorder)
        .font(.caption)
    }
  }
}
