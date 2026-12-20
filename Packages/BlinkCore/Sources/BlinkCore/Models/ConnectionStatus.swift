import Foundation

public enum ConnectionStatus: Sendable, Equatable {
  case unknown
  case online
  case offline(since: Date)
}
