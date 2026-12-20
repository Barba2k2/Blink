import Foundation
import Network

struct PairedConnection {
  let connection: NWConnection
  var nonce: Data?
  var framing: SignalFraming
}
