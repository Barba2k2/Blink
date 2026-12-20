/// What the iPhone knows about its Mac right now.
public enum MacLinkState: Sendable, Equatable {
  case searching
  case online
  case offline
  case noCommunication
}
