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

    func testRetailerApiIdsMatchNodeServer() {
        XCTAssertEqual(Retailer.costco.apiRetailerId, "costco")
        XCTAssertEqual(Retailer.fredMeyer.apiRetailerId, "fred_meyer")
        XCTAssertEqual(Retailer.walmart.apiRetailerId, "walmart")
    }

    func testMapsProductApiJSONToProductSummary() throws {
        let json = """
        {"retailerId":"walmart","gtin":"0000000001001","context":"Modeled for Walmart national assortment (local store availability may vary).","scoringModelVersion":"ScoringModel v1","alternativesCohort":{"mode":"leaf","leafCategoryId":"crackers","parentCategoryId":null,"thinLeaf":false,"scopeNote":null},"anchor":{"name":"Whole Wheat Crackers","brand":"Great Value","categoryId":"crackers","priceUsd":2.48,"unitSizeG":454,"ingredients":"whole wheat flour, sunflower oil, sea salt","allergens":["wheat"],"nutrition":{"servingSizeG":30,"calories":130,"saturatedFatG":0.5,"sodiumMg":180,"addedSugarsG":0,"fiberG":3,"proteinG":3},"imageUrl":null},"score":{"value":84,"rationale":"HealthFirst ScoringModel v1 for crackers: blends nutrients and ingredient heuristics; not medical advice.","breakdown":{"nutrientComponent":8,"ingredientPenalty":0,"positiveBonus":4,"notes":["Good fiber for the category.","Whole grain emphasis."]},"scoringModelVersion":"ScoringModel v1"},"alternatives":{"best_health":{"card":{"slot":"best_health","gtin":"0000000001003","name":"Sea Salt Pita Chips","brand":"Private Selection","score":75,"priceUsd":3.12,"unitPriceUsdPer100g":1.3744493392070485},"reasonIfEmpty":null,"reasonIfEmptyCode":null},"balanced":{"card":{"slot":"balanced","gtin":"0000000001002","name":"Buttery Crackers","brand":"Great Value","score":42,"priceUsd":1.97,"unitPriceUsdPer100g":0.43392070484581496},"reasonIfEmpty":null,"reasonIfEmptyCode":null},"cheapest":{"card":{"slot":"cheapest","gtin":"0000000001003","name":"Sea Salt Pita Chips","brand":"Private Selection","score":75,"priceUsd":3.12,"unitPriceUsdPer100g":1.3744493392070485},"reasonIfEmpty":null,"reasonIfEmptyCode":null}}}
        """
        let data = try XCTUnwrap(json.data(using: .utf8))
        let summary = try ProductAPIService.summary(fromProductApiJSON: data)
        XCTAssertEqual(summary.gtin, "0000000001001")
        XCTAssertEqual(summary.name, "Whole Wheat Crackers")
        XCTAssertEqual(summary.healthScore, 84)
        XCTAssertEqual(summary.packageDescription, "454 g")
        XCTAssertEqual(summary.nutritionPerServing.sodiumMg, 180)
        XCTAssertEqual(summary.alternatives.count, 3)
        XCTAssertEqual(summary.alternatives.first?.kind, .healthiest)
    }
}
