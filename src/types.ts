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

export interface AlternativeSlot {
  card: AlternativeCard | null;
  reasonIfEmpty: string | null;
}

export interface ProductDetailResponse {
  retailerId: RetailerId;
  gtin: string;
  context: string;
  scoringModelVersion: string;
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
