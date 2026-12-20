import SwiftData

@MainActor
public final class BlinkDatabase {
  let container: ModelContainer

  public init(inMemory: Bool = false) throws {
    let configuration = ModelConfiguration(isStoredInMemoryOnly: inMemory)
    container = try ModelContainer(
      for: OutageRecord.self, ObservationSpanRecord.self, SpeedTestRecord.self,
      configurations: configuration
    )
  }
}
