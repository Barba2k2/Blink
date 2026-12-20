import Foundation
import Network

struct PairedConnection {
  let connection: NWConnection
  let challenge: Data
  var nonce: Data?
  var framing: SignalFraming
}
