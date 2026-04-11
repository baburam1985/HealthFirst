import { describe, expect, it } from "vitest";
import {
  mergeAssortmentWithFacts,
  validateCatalogSources,
} from "../src/catalog/mergeCatalog.js";
import type { AssortmentRow, GtinFactRecord } from "../src/types.js";

const minimalFact = (gtin: string): GtinFactRecord => ({
  gtin,
  name: "Canonical",
  brand: "BrandCo",
  ingredients: "water",
  allergens: [],
  nutrition: { calories: 0 },
  imageUrl: null,
});

describe("validateCatalogSources", () => {
  it("rejects duplicate GTIN in facts", () => {
    const facts: GtinFactRecord[] = [minimalFact("1"), minimalFact("1")];
    const assortment: AssortmentRow[] = [
      {
        retailerId: "walmart",
        gtin: "1",
        categoryId: "x",
        priceUsd: 1,
        unitSizeG: 100,
      },
    ];
    expect(() => validateCatalogSources(facts, assortment)).toThrow(
      /duplicate GTIN in gtinFacts/,
    );
  });

  it("rejects duplicate retailer+gtin in assortment", () => {
    const facts = [minimalFact("1")];
    const assortment: AssortmentRow[] = [
      {
        retailerId: "walmart",
        gtin: "1",
        categoryId: "a",
        priceUsd: 1,
        unitSizeG: 100,
      },
      {
        retailerId: "walmart",
        gtin: "1",
        categoryId: "b",
        priceUsd: 2,
        unitSizeG: 100,
      },
    ];
    expect(() => validateCatalogSources(facts, assortment)).toThrow(
      /duplicate assortment key/,
    );
  });

  it("rejects assortment without facts", () => {
    const facts = [minimalFact("1")];
    const assortment: AssortmentRow[] = [
      {
        retailerId: "walmart",
        gtin: "2",
        categoryId: "a",
        priceUsd: 1,
        unitSizeG: 100,
      },
    ];
    expect(() => validateCatalogSources(facts, assortment)).toThrow(
      /unknown GTIN/,
    );
  });

  it("rejects orphan facts", () => {
    const facts = [minimalFact("1"), minimalFact("2")];
    const assortment: AssortmentRow[] = [
      {
        retailerId: "walmart",
        gtin: "1",
        categoryId: "a",
        priceUsd: 1,
        unitSizeG: 100,
      },
    ];
    expect(() => validateCatalogSources(facts, assortment)).toThrow(/orphan/);
  });
});

describe("mergeAssortmentWithFacts", () => {
  it("uses canonical nutrition from facts and retailer price from assortment", () => {
    const facts: GtinFactRecord[] = [
      {
        gtin: "0000000000999",
        name: "Canonical Name",
        brand: "Canonical Brand",
        ingredients: "sugar, spice",
        allergens: ["milk"],
        nutrition: { calories: 42, sodiumMg: 9 },
        imageUrl: "https://example.com/x.png",
      },
    ];
    const assortment: AssortmentRow[] = [
      {
        retailerId: "costco",
        gtin: "0000000000999",
        categoryId: "snacks",
        priceUsd: 12.34,
        unitSizeG: 500,
      },
    ];
    const [row] = mergeAssortmentWithFacts(facts, assortment);
    expect(row.retailerId).toBe("costco");
    expect(row.gtin).toBe("0000000000999");
    expect(row.name).toBe("Canonical Name");
    expect(row.brand).toBe("Canonical Brand");
    expect(row.categoryId).toBe("snacks");
    expect(row.priceUsd).toBe(12.34);
    expect(row.unitSizeG).toBe(500);
    expect(row.ingredients).toBe("sugar, spice");
    expect(row.allergens).toEqual(["milk"]);
    expect(row.nutrition).toEqual({ calories: 42, sodiumMg: 9 });
    expect(row.imageUrl).toBe("https://example.com/x.png");
  });

  it("applies optional listing overrides without changing composition fields", () => {
    const facts: GtinFactRecord[] = [minimalFact("1")];
    const assortment: AssortmentRow[] = [
      {
        retailerId: "walmart",
        gtin: "1",
        categoryId: "x",
        priceUsd: 1,
        unitSizeG: 100,
        listingName: "Shelf Title",
        listingBrand: "Store Brand",
      },
    ];
    const [row] = mergeAssortmentWithFacts(facts, assortment);
    expect(row.name).toBe("Shelf Title");
    expect(row.brand).toBe("Store Brand");
    expect(row.ingredients).toBe("water");
  });
});
