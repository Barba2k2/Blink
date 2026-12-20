import Foundation

struct WebhookPayload: Encodable {
  let event: String
  let startedAt: Date
  let endedAt: Date
  let durationSeconds: Int
}
