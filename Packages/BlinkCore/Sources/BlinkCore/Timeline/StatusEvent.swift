import Foundation

public struct StatusEvent: Codable, Sendable, Equatable, Identifiable {
  public let id: UUID
  public let kind: StatusEventKind
  public let date: Date

  public init(id: UUID = UUID(), kind: StatusEventKind, date: Date) {
    self.id = id
    self.kind = kind
    self.date = date
  }
}
