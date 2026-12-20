import Testing
@testable import BlinkCore

@Suite struct PathSnapshotProviderTests {
  @Test func readsTheCurrentPathWithoutHanging() async {
    let snapshot = await PathSnapshotProvider.current()
    print("PATH_SNAPSHOT \(snapshot)")
    if snapshot.isSatisfied { #expect(snapshot.interfaceName != nil) }
  }
}
