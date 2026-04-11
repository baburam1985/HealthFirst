import { pickAlternatives } from "./alternatives.js";
import { resolveAlternativeCandidates } from "./catalog/alternativeCohort.js";
import { findProduct } from "./catalog/loadCatalog.js";
import { assertValidGtin, normalizeGtin } from "./gtin.js";
import { scoreProduct } from "./scoring.js";
import type { ProductDetailResponse, RetailerId } from "./types.js";
import { ProductApiError } from "./types.js";

const RETAILERS: RetailerId[] = ["costco", "fred_meyer", "walmart"];

function contextCopy(retailer: RetailerId): string {
  switch (retailer) {
    case "costco":
      return "Modeled for Costco warehouse-style assortment in your area (not aisle-level inventory).";
    case "fred_meyer":
      return "Modeled for Fred Meyer / Kroger-family banner availability (region may vary).";
    case "walmart":
      return "Modeled for Walmart national assortment (local store availability may vary).";
    default:
      return "Retailer-scoped catalog preview.";
  }
}

export function getProductDetail(
  retailerId: string,
  gtinRaw: string,
): ProductDetailResponse {
  if (!RETAILERS.includes(retailerId as RetailerId)) {
    throw new ProductApiError(
      "BAD_RETAILER",
      `Unknown retailer_id. Expected one of: ${RETAILERS.join(", ")}.`,
      404,
    );
  }
  const retailer = retailerId as RetailerId;
  const gtin = normalizeGtin(gtinRaw);
  assertValidGtin(gtin);

  const row = findProduct(retailer, gtin);
  if (!row) {
    throw new ProductApiError(
      "NOT_FOUND",
      "Unknown GTIN for this retailer in the MVP seed catalog.",
      404,
    );
  }

  const anchorScore = scoreProduct(row, row.categoryId);
  const { candidates, cohort } = resolveAlternativeCandidates(retailer, row);
  const alternatives = pickAlternatives(row, anchorScore, candidates);

  return {
    retailerId: retailer,
    gtin: row.gtin,
    context: contextCopy(retailer),
    scoringModelVersion: anchorScore.scoringModelVersion,
    alternativesCohort: cohort,
    anchor: {
      name: row.name,
      brand: row.brand,
      categoryId: row.categoryId,
      priceUsd: row.priceUsd,
      unitSizeG: row.unitSizeG,
      ingredients: row.ingredients,
      allergens: row.allergens,
      nutrition: row.nutrition,
      imageUrl: row.imageUrl,
    },
    score: anchorScore,
    alternatives,
  };
}
