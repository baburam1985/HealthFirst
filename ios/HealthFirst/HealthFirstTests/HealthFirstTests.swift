import XCTest

@testable import HealthFirst

final class HealthFirstTests: XCTestCase {
    func testRetailerTitlesMatchSpecMerchants() {
        XCTAssertEqual(Retailer.costco.title, "Costco")
        XCTAssertEqual(Retailer.fredMeyer.title, "Fred Meyer")
        XCTAssertEqual(Retailer.walmart.title, "Walmart")
    }

    func testGTINNormalizationStripsNonDigits() {
        XCTAssertEqual(GTIN.normalizedDigits(" 004-90000-46485 "), "0049000046485")
    }

    func testGTINPlausibleLength() {
        XCTAssertFalse(GTIN.isPlausible("1234567"))
        XCTAssertTrue(GTIN.isPlausible("12345678"))
        XCTAssertTrue(GTIN.isPlausible(String(repeating: "1", count: 14)))
        XCTAssertFalse(GTIN.isPlausible(String(repeating: "1", count: 15)))
    }

    func testMockCatalogReturnsDemoProduct() {
        let service = MockCatalogService()
        let product = service.lookupProduct(retailer: .walmart, gtinDigits: MockCatalogService.demoGTIN)
        XCTAssertNotNil(product)
        XCTAssertEqual(product?.gtin, MockCatalogService.demoGTIN)
        XCTAssertEqual(product?.alternatives.count, 3)
        XCTAssertEqual(product?.nutritionPerServing.calories, 130)
        XCTAssertEqual(product?.nutritionPerServing.sodiumMg, 180)
        XCTAssertFalse(product?.scoreDrivers.isEmpty ?? true)
        XCTAssertFalse(product?.interpretationBullets.isEmpty ?? true)
        XCTAssertFalse(product?.allergenCallouts.isEmpty ?? true)
    }

    func testMockCatalogUnknownGTINReturnsNil() {
        let service = MockCatalogService()
        XCTAssertNil(service.lookupProduct(retailer: .costco, gtinDigits: "9999999999999"))
    }
}
