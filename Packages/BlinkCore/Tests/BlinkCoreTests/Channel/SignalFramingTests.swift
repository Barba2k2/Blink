import Foundation
import Testing

@testable import BlinkCore

@Suite struct SignalFramingTests {
  @Test func splitsConcatenatedFrames() {
    var framing = SignalFraming()
    let stream = SignalFraming.frame(Data([1, 2])) + SignalFraming.frame(Data([3]))
    #expect(framing.append(stream) == [Data([1, 2]), Data([3])])
  }

  @Test func reassemblesAFrameSplitAcrossReads() {
    var framing = SignalFraming()
    let frame = SignalFraming.frame(Data([9, 8, 7]))
    #expect(framing.append(frame.prefix(3)) == [])
    #expect(framing.append(frame.dropFirst(3).prefix(2)) == [])
    #expect(framing.append(frame.dropFirst(5)) == [Data([9, 8, 7])])
  }

  @Test func oversizedLengthMarksStreamCorrupt() {
    var framing = SignalFraming()
    #expect(framing.append(Data([0xFF, 0xFF, 0xFF, 0xFF, 1])) == nil)
  }
}
