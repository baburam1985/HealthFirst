export type RetailerId = "costco" | "fred_meyer" | "walmart";

export type AlternativeSlotKey = "best_health" | "balanced" | "cheapest";

export interface NutritionFacts {
  servingSizeG?: number;
  calories?: number;
  saturatedFatG?: number;
  sodiumMg?: number;
  addedSugarsG?: number;
  fiberG?: number;
  proteinG?: number;
}

/** Canonical product identity + composition keyed by GTIN (spec.md §8). */
export interface GtinFactRecord {
  gtin: string;
  name: string;
  brand: string;
  ingredients: string;
  allergens: string[];
  nutrition: NutritionFacts;
  imageUrl: string | null;
}

/** Retailer assortment / shelf row; joins to {@link GtinFactRecord} on `gtin`. */
export interface AssortmentRow {
  retailerId: RetailerId;
  gtin: string;
  categoryId: string;
  priceUsd: number | null;
  unitSizeG: number;
  /** Optional shelf label when it differs from canonical `GtinFactRecord` naming. */
  listingName?: string;
  listingBrand?: string;
}

export interface CatalogRow {
  retailerId: RetailerId;
  gtin: string;
  name: string;
  brand: string;
  categoryId: string;
  priceUsd: number | null;
  unitSizeG: number;
  ingredients: string;
  allergens: string[];
  nutrition: NutritionFacts;
  imageUrl: string | null;
}

export interface ScoreBreakdown {
  nutrientComponent: number;
  ingredientPenalty: number;
  positiveBonus: number;
  notes: string[];
}

export interface ProductScore {
  value: number;
  rationale: string;
  breakdown: ScoreBreakdown;
  scoringModelVersion: string;
}

export interface AlternativeCard {
  slot: AlternativeSlotKey;
  gtin: string;
  name: string;
  brand: string;
  score: number;
  priceUsd: number | null;
  unitPriceUsdPer100g: number | null;
}

/** Machine-readable empty / warning reason for alternative slots (API contract hardening). */
export type AlternativeEmptyReasonCode =
  | "NO_COMPARABLE_ITEMS"
  | "ANCHOR_PRICE_UNKNOWN"
  | "NO_PRICED_ALTERNATIVES"
  | "QUALITY_FLOOR_RELAXED"
  | null;

export interface AlternativeSlot {
  card: AlternativeCard | null;
  reasonIfEmpty: string | null;
  reasonIfEmptyCode: AlternativeEmptyReasonCode;
}

export interface AlternativesCohortMeta {
  mode: "leaf" | "parent_fallback";
  leafCategoryId: string;
  parentCategoryId: string | null;
  thinLeaf: boolean;
  scopeNote: string | null;
}

export interface ProductDetailResponse {
  retailerId: RetailerId;
  gtin: string;
  context: string;
  scoringModelVersion: string;
  alternativesCohort: AlternativesCohortMeta;
  anchor: {
    name: string;
    brand: string;
    categoryId: string;
    priceUsd: number | null;
    unitSizeG: number;
    ingredients: string;
    allergens: string[];
    nutrition: NutritionFacts;
    imageUrl: string | null;
  };
  score: ProductScore;
  alternatives: Record<AlternativeSlotKey, AlternativeSlot>;
}

export type ApiErrorCode = "NOT_FOUND" | "INVALID_GTIN" | "BAD_RETAILER";

export class ProductApiError extends Error {
  constructor(
    readonly code: ApiErrorCode,
    message: string,
    readonly httpStatus: number,
  ) {
    super(message);
    this.name = "ProductApiError";
  }
}
