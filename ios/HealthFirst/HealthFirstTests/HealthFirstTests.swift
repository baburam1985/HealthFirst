import XCTest

@testable import HealthFirst

final class HealthFirstTests: XCTestCase {
    func testRetailerTitlesMatchSpecMerchants() {
        XCTAssertEqual(Retailer.costco.title, "Costco")
        XCTAssertEqual(Retailer.fredMeyer.title, "Fred Meyer")
        XCTAssertEqual(Retailer.walmart.title, "Walmart")
    }
}
