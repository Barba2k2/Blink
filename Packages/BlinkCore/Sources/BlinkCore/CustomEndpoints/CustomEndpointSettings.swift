import Foundation
import Observation

@MainActor
@Observable
public final class CustomEndpointSettings {
  public private(set) var texts: [String]
  @ObservationIgnored private let defaults: UserDefaults

  public var targets: [URL] { CustomEndpointValidator.targets(from: texts) }

  public init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
    let stored = defaults.stringArray(forKey: "customEndpoints") ?? []
    texts = (stored + ["", ""]).prefix(2).map { $0 }
  }

  public func setText(_ text: String, at index: Int) {
    guard texts.indices.contains(index) else { return }
    texts[index] = text
    defaults.set(texts, forKey: "customEndpoints")
  }
}
