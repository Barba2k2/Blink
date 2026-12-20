import Foundation
import Testing
@testable import BlinkCore

@Suite struct ReliabilityCalculatorTests {
  private let origin = Date(timeIntervalSince1970: 0)

  private func date(_ seconds: TimeInterval) -> Date { origin.addingTimeInterval(seconds) }

  private func span(_ start: TimeInterval, _ end: TimeInterval) -> ObservationSpan {
    ObservationSpan(startedAt: date(start), endedAt: date(end))
  }

  private func outage(_ start: TimeInterval, _ end: TimeInterval) -> Outage {
    Outage(startedAt: date(start), endedAt: date(end))
  }

  private var window: DateInterval { DateInterval(start: date(0), end: date(1000)) }

  @Test func noObservationMeansNoScore() {
    #expect(ReliabilityCalculator.score(spans: [], outages: [], window: window) == nil)
  }

  @Test func noOutagesScoresHundred() {
    #expect(ReliabilityCalculator.score(spans: [span(0, 1000)], outages: [], window: window) == 100)
  }

  @Test func tenPercentDowntimeScoresNinety() {
    let score = ReliabilityCalculator.score(spans: [span(0, 1000)], outages: [outage(100, 200)], window: window)
    #expect(score == 90)
  }

  @Test func tinyDowntimeNeverRoundsUpToHundred() {
    let score = ReliabilityCalculator.score(spans: [span(0, 1000)], outages: [outage(100, 101)], window: window)
    #expect(score == 99)
  }

  @Test func sleepGapIsNotCountedAsDowntime() {
    let spans = [span(0, 400), span(600, 1000)]
    #expect(ReliabilityCalculator.score(spans: spans, outages: [], window: window) == 100)
  }

  @Test func outageOverlappingSleepOnlyCountsObservedPart() {
    let spans = [span(0, 400), span(600, 1000)]
    // outage 300...700: observed overlap = 100 (300-400) + 100 (600-700); observed total 800.
    let score = ReliabilityCalculator.score(spans: spans, outages: [outage(300, 700)], window: window)
    #expect(score == 75)
  }

  @Test func spansOutsideWindowAreIgnored() {
    let score = ReliabilityCalculator.score(spans: [span(2000, 3000)], outages: [], window: window)
    #expect(score == nil)
  }
}
