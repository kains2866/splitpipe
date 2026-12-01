import XCTest

final class AppRuleTests: XCTestCase {
    private let kite = RouteID.vpn("kite")
    private let otherVPN = RouteID.vpn("other")

    func testSelectingVPNForNewRuleUsesSystemFallback() {
        XCTAssertEqual(AppRule.selecting(kite, previous: nil), AppRule(route: kite, fallback: Fallback.system))
    }

    func testSelectingVPNFromDirectUsesSystemFallback() {
        let previous = AppRule(route: RouteID.direct, fallback: Fallback.block)
        XCTAssertEqual(AppRule.selecting(kite, previous: previous).fallback, Fallback.system)
    }

    func testReselectingExistingVPNPreservesBlockFallback() {
        let previous = AppRule(route: kite, fallback: Fallback.block)
        XCTAssertEqual(AppRule.selecting(kite, previous: previous), previous)
    }

    func testChangingVPNPreservesBlockFallback() {
        let previous = AppRule(route: kite, fallback: Fallback.block)
        XCTAssertEqual(AppRule.selecting(otherVPN, previous: previous).fallback, Fallback.block)
    }

    func testChangingVPNToItsOwnFallbackUsesSystemFallback() {
        let previous = AppRule(route: kite, fallback: Fallback.alt(otherVPN))
        XCTAssertEqual(AppRule.selecting(otherVPN, previous: previous).fallback, Fallback.system)
    }

    func testExplicitDirectDisablesFallbackWithoutChangingStoredRule() {
        let stored = AppRule(route: RouteID.direct, fallback: Fallback.system)
        XCTAssertEqual(stored.explicitRoutingRule.fallback, Fallback.block)
        XCTAssertEqual(stored.fallback, Fallback.system)
    }

    func testExplicitVPNKeepsStoredAlternateFallback() {
        let stored = AppRule(route: kite, fallback: Fallback.alt(otherVPN))
        XCTAssertEqual(stored.explicitRoutingRule, stored)
    }

    func testExplicitDirectBindsPhysicalInterfaceEvenWhenItIsTheDefault() {
        let network = NetworkState(physical: "en0", defaultInterface: "en0")
        XCTAssertEqual(network.directMode(requirePhysicalInterface: true), .bound)
        XCTAssertEqual(network.directMode, .system)
    }

    func testExplicitDirectRequiresPhysicalRouteWhenVPNIsTheDefault() {
        let network = NetworkState(physical: "en0", defaultInterface: "utun6")
        XCTAssertEqual(network.directMode(requirePhysicalInterface: true), .unavailable)
    }
}
