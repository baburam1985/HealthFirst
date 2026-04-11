import type {
  AssortmentRow,
  CatalogRow,
  GtinFactRecord,
  RetailerId,
} from "../types.js";

/**
 * GTIN-centric facts win for composition, allergens, nutrition, and imagery.
 * Retailer rows supply assortment, price, pack size, category (alternatives),
 * and optional listing title/brand when the shelf label differs from canonical naming.
 */
export function mergeAssortmentWithFacts(
  facts: readonly GtinFactRecord[],
  assortment: readonly AssortmentRow[],
): CatalogRow[] {
  validateCatalogSources(facts, assortment);
  const factByGtin = new Map(facts.map((f) => [f.gtin, f]));
  return assortment.map((shelf) => {
    const fact = factByGtin.get(shelf.gtin);
    if (!fact) {
      throw new Error(
        `Catalog integrity: missing GTIN facts for assortment row (${shelf.retailerId}, ${shelf.gtin}).`,
      );
    }
    return {
      retailerId: shelf.retailerId,
      gtin: fact.gtin,
      name: shelf.listingName ?? fact.name,
      brand: shelf.listingBrand ?? fact.brand,
      categoryId: shelf.categoryId,
      priceUsd: shelf.priceUsd,
      unitSizeG: shelf.unitSizeG,
      ingredients: fact.ingredients,
      allergens: fact.allergens,
      nutrition: fact.nutrition,
      imageUrl: fact.imageUrl,
    };
  });
}

export function validateCatalogSources(
  facts: readonly GtinFactRecord[],
  assortment: readonly AssortmentRow[],
): void {
  const seenGtin = new Set<string>();
  for (const f of facts) {
    if (seenGtin.has(f.gtin)) {
      throw new Error(
        `Catalog integrity: duplicate GTIN in gtinFacts (${f.gtin}).`,
      );
    }
    seenGtin.add(f.gtin);
  }

  const seenAssortment = new Set<string>();
  for (const s of assortment) {
    const key = assortmentKey(s.retailerId, s.gtin);
    if (seenAssortment.has(key)) {
      throw new Error(
        `Catalog integrity: duplicate assortment key (${s.retailerId}, ${s.gtin}).`,
      );
    }
    seenAssortment.add(key);
    if (!seenGtin.has(s.gtin)) {
      throw new Error(
        `Catalog integrity: assortment references unknown GTIN ${s.gtin} (retailer ${s.retailerId}).`,
      );
    }
  }

  const referenced = new Set(assortment.map((s) => s.gtin));
  for (const f of facts) {
    if (!referenced.has(f.gtin)) {
      throw new Error(
        `Catalog integrity: GTIN ${f.gtin} has facts but no assortment rows (orphan facts break demos).`,
      );
    }
  }
}

function assortmentKey(retailerId: RetailerId, gtin: string): string {
  return `${retailerId}\0${gtin}`;
}
