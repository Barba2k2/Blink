import Foundation
import Testing
@testable import BlinkCore

@Suite struct OutageDetectorTests {
  private let url = URL(string: "https://example.com")!
  private let start = Date(timeIntervalSince1970: 1_000)

  private func round(_ succeeded: Bool, at date: Date) -> [ProbeResult] {
    [ProbeResult(target: url, succeeded: succeeded, finishedAt: date)]
  }

  @Test func firstSuccessGoesOnlineWithoutEvent() {
    var detector = OutageDetector(failuresToConfirm: 2)
    #expect(detector.record(round: round(true, at: start), at: start) == nil)
    #expect(detector.status == .online)
  }

  @Test func singleFailureDoesNotConfirmOutage() {
    var detector = OutageDetector(failuresToConfirm: 2)
    _ = detector.record(round: round(true, at: start), at: start)
    #expect(detector.record(round: round(false, at: start + 5), at: start + 5) == nil)
    #expect(detector.status == .online)
  }

  @Test func twoFailuresConfirmOutageFromFirstFailure() {
    var detector = OutageDetector(failuresToConfirm: 2)
    _ = detector.record(round: round(true, at: start), at: start)
    _ = detector.record(round: round(false, at: start + 5), at: start + 5)
    let event = detector.record(round: round(false, at: start + 10), at: start + 10)
    #expect(event == .wentOffline(since: start + 5))
    #expect(detector.status == .offline(since: start + 5))
  }

  @Test func outageAlertsOnlyOnce() {
    var detector = OutageDetector(failuresToConfirm: 2)
    _ = detector.record(round: round(false, at: start), at: start)
    _ = detector.record(round: round(false, at: start + 5), at: start + 5)
    #expect(detector.record(round: round(false, at: start + 10), at: start + 10) == nil)
  }

  @Test func recoveryReportsRealDuration() {
    var detector = OutageDetector(failuresToConfirm: 2)
    _ = detector.record(round: round(false, at: start), at: start)
    _ = detector.record(round: round(false, at: start + 5), at: start + 5)
    guard case .recovered(let outage)? = detector.record(round: round(true, at: start + 134), at: start + 134) else {
      Issue.record("expected recovery event")
      return
    }
    #expect(outage.startedAt == start)
    #expect(outage.duration == 134)
    #expect(detector.status == .online)
  }

  @Test func oneControlTargetAnsweringKeepsOnline() {
    var detector = OutageDetector(failuresToConfirm: 2)
    let mixed = [
      ProbeResult(target: url, succeeded: false, finishedAt: start),
      ProbeResult(target: URL(string: "https://example.org")!, succeeded: true, finishedAt: start)
    ]
    _ = detector.record(round: mixed, at: start)
    _ = detector.record(round: mixed, at: start + 5)
    #expect(detector.status == .online)
  }

  @Test func emptyRoundIsIgnored() {
    var detector = OutageDetector(failuresToConfirm: 1)
    #expect(detector.record(round: [], at: start) == nil)
    #expect(detector.status == .unknown)
  }
}
