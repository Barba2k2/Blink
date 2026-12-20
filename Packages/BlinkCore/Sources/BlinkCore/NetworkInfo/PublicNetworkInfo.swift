public struct PublicNetworkInfo: Sendable, Equatable, Decodable {
  public let address: String
  public let org: String?
  public let country: String?

  private enum CodingKeys: String, CodingKey {
    case address = "ip"
    case org
    case country
  }

  public init(address: String, org: String?, country: String?) {
    self.address = address
    self.org = org
    self.country = country
  }
}
