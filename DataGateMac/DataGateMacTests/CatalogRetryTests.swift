import XCTest
@testable import DataGateMac

final class CatalogRetryTests: XCTestCase {
    private let policy = CatalogRetryPolicy(automaticFailoverEnabled: true, vpnHandshakeTimeoutMs: 15000,
        sameServerRetryCount: 1, maxAlternativeServers: 2, maxRecoveryDurationSeconds: 60)

    func testRankingChangesDoNotRepeatFailedServers() {
        var cycle = CatalogRetryCycle()
        XCTAssertEqual(cycle.next(current: 1, eligible: [2,1], policy: policy, now: 1), .retry(1))
        XCTAssertEqual(cycle.next(current: 1, eligible: [2,1], policy: policy, now: 2), .retry(2))
        XCTAssertEqual(cycle.next(current: 2, eligible: [1,2,2,3], policy: policy, now: 3), .retry(3))
        XCTAssertEqual(cycle.next(current: 3, eligible: [3,2,1], policy: policy, now: 4), .allFailed)
        XCTAssertEqual(cycle.next(current: 3, eligible: [4], policy: policy, now: 5), .exhausted)
    }

    func testRevokedAndExpired() {
        var cycle = CatalogRetryCycle()
        XCTAssertEqual(cycle.next(current: 1, eligible: [0,2], policy: policy, now: 1), .retry(2))
        XCTAssertEqual(cycle.next(current: 2, eligible: [3], policy: policy, now: 61), .exhausted)
    }

    func testEmptyAndDisabled() {
        var cycle = CatalogRetryCycle()
        XCTAssertEqual(cycle.next(current: 1, eligible: [], policy: policy, now: 1), .unavailable)
        let off = CatalogRetryPolicy(automaticFailoverEnabled: false, vpnHandshakeTimeoutMs: 15000,
            sameServerRetryCount: 1, maxAlternativeServers: 2, maxRecoveryDurationSeconds: 60)
        XCTAssertEqual(cycle.next(current: 1, eligible: [2], policy: off, now: 2), .unavailable)
    }
}
