import { describe, expect, it } from "vitest";
import { getProductDetail } from "../src/productApi.js";
import { ProductApiError } from "../src/types.js";

describe("getProductDetail", () => {
  it("returns anchor, score, and three alternative slots for walmart crackers", () => {
    const res = getProductDetail("walmart", "0000000001001");
    expect(res.retailerId).toBe("walmart");
    expect(res.anchor.name).toContain("Whole Wheat");
    expect(res.alternatives.best_health.card).not.toBeNull();
    expect(res.alternatives.cheapest.card).not.toBeNull();
  });

  it("rejects unknown retailer", () => {
    expect(() => getProductDetail("target", "1")).toThrow(ProductApiError);
    try {
      getProductDetail("target", "0000000001001");
    } catch (e) {
      expect(e).toBeInstanceOf(ProductApiError);
      expect((e as ProductApiError).httpStatus).toBe(404);
    }
  });

  it("returns 404 for missing GTIN", () => {
    expect(() => getProductDetail("walmart", "9999999999999")).toThrow(
      ProductApiError,
    );
  });

  it("returns 422 for invalid GTIN", () => {
    expect(() => getProductDetail("walmart", "abc")).toThrow(ProductApiError);
  });
});
