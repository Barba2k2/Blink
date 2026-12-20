import Foundation

public enum DiagnosisTextHelper {
  public static func text(for diagnosis: Diagnosis) -> DiagnosisText {
    switch diagnosis {
    case .healthy:
      DiagnosisText(
        title: String(localized: "Internet reachable", bundle: .module),
        detail: String(localized: "Mac, router and internet are all answering.", bundle: .module)
      )
    case .macDisconnected(let interface):
      DiagnosisText(
        title: String(localized: "Mac disconnected from the network", bundle: .module),
        detail: interface.map { String(localized: "Interface \($0) has no usable route.", bundle: .module) }
          ?? String(localized: "No network interface has a usable route.", bundle: .module)
      )
    case .routerUnreachable(let gateway):
      DiagnosisText(
        title: String(localized: "Router not answering", bundle: .module),
        detail: String(
          localized: "The router at \(gateway) did not respond. This can also happen if Local Network access is denied for Blink.",
          bundle: .module)
      )
    case .internetUnreachable(let gateway):
      DiagnosisText(
        title: String(localized: "Connected, but no internet", bundle: .module),
        detail: String(
          localized: "The router at \(gateway) answers, but the control checks fail. The problem is probably past the router.",
          bundle: .module)
      )
    case .inconclusive(.noGatewayKnown):
      DiagnosisText(
        title: String(localized: "Inconclusive", bundle: .module),
        detail: String(localized: "Blink could not find the router to test. The failing stage is unknown.", bundle: .module)
      )
    case .inconclusive(.routerNotChecked):
      DiagnosisText(
        title: String(localized: "Inconclusive", bundle: .module),
        detail: String(localized: "The router check did not run. The failing stage is unknown.", bundle: .module)
      )
    }
  }
}
