import Foundation

public enum CustomEndpointValidator {
  /// A well-formed https URL with a host, or nil.
  public static func httpsURL(from text: String) -> URL? {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard let url = URL(string: trimmed), url.scheme?.lowercased() == "https", url.host()?.isEmpty == false else {
      return nil
    }
    return url
  }

  /// Keeps only well-formed https URLs, in order, at most two.
  public static func targets(from texts: [String]) -> [URL] {
    Array(texts.compactMap(httpsURL(from:)).prefix(2))
  }
}
