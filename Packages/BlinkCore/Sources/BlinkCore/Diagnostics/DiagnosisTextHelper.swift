public enum DiagnosisTextHelper {
  public static func text(for diagnosis: Diagnosis) -> DiagnosisText {
    switch diagnosis {
    case .healthy:
      DiagnosisText(title: "Internet reachable", detail: "Mac, router and internet are all answering.")
    case .macDisconnected(let interface):
      DiagnosisText(
        title: "Mac disconnected from the network",
        detail: interface.map { "Interface \($0) has no usable route." } ?? "No network interface has a usable route."
      )
    case .routerUnreachable(let gateway):
      DiagnosisText(
        title: "Router not answering",
        detail: "The router at \(gateway) did not respond. This can also happen if Local Network access is denied for Blink."
      )
    case .internetUnreachable(let gateway):
      DiagnosisText(
        title: "Connected, but no internet",
        detail: "The router at \(gateway) answers, but the control checks fail. The problem is probably past the router."
      )
    case .inconclusive(.noGatewayKnown):
      DiagnosisText(title: "Inconclusive", detail: "Blink could not find the router to test. The failing stage is unknown.")
    case .inconclusive(.routerNotChecked):
      DiagnosisText(title: "Inconclusive", detail: "The router check did not run. The failing stage is unknown.")
    }
  }
}
