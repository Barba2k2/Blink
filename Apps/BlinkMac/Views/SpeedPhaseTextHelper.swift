import BlinkCore

enum SpeedPhaseTextHelper {
  static func buttonTitle(for phase: SpeedTestPhase) -> String {
    switch phase {
    case .idle: "Run speed test"
    case .measuringLatency: "Measuring latency…"
    case .downloading: "Testing download…"
    case .uploading: "Testing upload…"
    }
  }
}
