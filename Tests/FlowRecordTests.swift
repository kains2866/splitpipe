import XCTest

final class FlowRecordTests: XCTestCase {
    private let legacyBlock: [String: Any] = [
        "id": 1, "date": 0, "app": "example.browser", "remote": "[2001:db8::1]:443",
        "proto": "tcp", "route": "Blocked", "state": "blocked", "ruleRoute": "vpn:kite",
        "actualRoute": "block", "bytesOut": 0, "bytesIn": 0
    ]

    func testRejectedIPv6AndUnavailableRouteSurviveStatusEncodingAsDistinctReasons() throws {
        let ipv6 = try roundTrip(overrides: ["failureReason": "ipv6Rejected"])
        let unavailable = try roundTrip(overrides: ["failureReason": "routeUnavailable"])

        XCTAssertEqual(ipv6["failureReason"] as? String, "ipv6Rejected")
        XCTAssertEqual(unavailable["failureReason"] as? String, "routeUnavailable")
        XCTAssertEqual(unavailable["state"] as? String, "blocked")
    }

    func testTCPConnectFailureKeepsItsSelectedRoute() throws {
        let encoded = try roundTrip(overrides: [
            "failureReason": "tcpConnectFailed", "route": "Kite", "state": "closed", "actualRoute": "vpn:kite"
        ])

        XCTAssertEqual(encoded["failureReason"] as? String, "tcpConnectFailed")
        XCTAssertEqual(encoded["actualRoute"] as? String, "vpn:kite")
        XCTAssertEqual(encoded["state"] as? String, "closed")
    }

    func testLegacyBlockDecodesWithoutAFailureReason() throws {
        let encoded = try roundTrip()

        XCTAssertNil(encoded["failureReason"])
        XCTAssertEqual(encoded["state"] as? String, "blocked")
    }

    private func roundTrip(overrides: [String: Any] = [:]) throws -> [String: Any] {
        let payload = legacyBlock.merging(overrides) { _, override in override }
        let record = try JSONDecoder().decode(FlowRecord.self, from: JSONSerialization.data(withJSONObject: payload))
        return try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(record)) as? [String: Any])
    }
}
