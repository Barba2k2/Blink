import Testing
@testable import BlinkCore

@Suite struct SpeedMathTests {
  @Test func convertsBytesAndSecondsToMbps() {
    #expect(SpeedMath.mbps(bytes: 12_500_000, seconds: 1) == 100)
    #expect(SpeedMath.mbps(bytes: 25_000_000, seconds: 4) == 50)
  }

  @Test func zeroDurationDoesNotDivideByZero() {
    #expect(SpeedMath.mbps(bytes: 1_000, seconds: 0) == 0)
  }

  @Test func medianHandlesOddEvenAndEmpty() {
    #expect(SpeedMath.median([5, 1, 3]) == 3)
    #expect(SpeedMath.median([4, 1, 3, 2]) == 2.5)
    #expect(SpeedMath.median([]) == 0)
  }
}
