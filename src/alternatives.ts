import { scoreProduct } from "./scoring.js";
import type {
  AlternativeCard,
  AlternativeEmptyReasonCode,
  AlternativeSlot,
  AlternativeSlotKey,
  CatalogRow,
  ProductScore,
} from "./types.js";

function unitPricePer100g(row: CatalogRow): number | null {
  if (row.priceUsd == null || row.unitSizeG <= 0) return null;
  return row.priceUsd / (row.unitSizeG / 100);
}

function toCard(
  row: CatalogRow,
  score: number,
  slot: AlternativeSlotKey,
): AlternativeCard {
  return {
    slot,
    gtin: row.gtin,
    name: row.name,
    brand: row.brand,
    score,
    priceUsd: row.priceUsd,
    unitPriceUsdPer100g: unitPricePer100g(row),
  };
}

export interface PickerConfig {
  balancedPriceBand: number;
  cheapestMinScoreFloorDelta: number;
  cheapestAbsoluteFloor: number;
}

const defaultConfig: PickerConfig = {
  balancedPriceBand: 0.2,
  cheapestMinScoreFloorDelta: 12,
  cheapestAbsoluteFloor: 42,
};

export function pickAlternatives(
  anchor: CatalogRow,
  anchorScore: ProductScore,
  candidates: CatalogRow[],
  config: PickerConfig = defaultConfig,
): Record<AlternativeSlotKey, AlternativeSlot> {
  const scored = candidates.map((c) => ({
    row: c,
    score: scoreProduct(c, c.categoryId),
  }));

  const empty = (
    reason: string,
    code: Exclude<AlternativeEmptyReasonCode, null>,
  ): AlternativeSlot => ({
    card: null,
    reasonIfEmpty: reason,
    reasonIfEmptyCode: code,
  });

  const filled = (card: AlternativeCard): AlternativeSlot => ({
    card,
    reasonIfEmpty: null,
    reasonIfEmptyCode: null,
  });

  const slot = (
    card: AlternativeCard | null,
    reason: string | null,
    code: AlternativeEmptyReasonCode,
  ): AlternativeSlot => ({
    card,
    reasonIfEmpty: reason,
    reasonIfEmptyCode: code,
  });

  if (scored.length === 0) {
    const msg = "Not enough comparable items in catalog for this retailer.";
    return {
      best_health: empty(msg, "NO_COMPARABLE_ITEMS"),
      balanced: empty(msg, "NO_COMPARABLE_ITEMS"),
      cheapest: empty(msg, "NO_COMPARABLE_ITEMS"),
    };
  }

  const best = scored.reduce((a, b) => (b.score.value > a.score.value ? b : a));
  const bestCard = filled(toCard(best.row, best.score.value, "best_health"));

  let balancedCard: AlternativeCard | null = null;
  let balancedReason: string | null = null;
  let balancedCode: AlternativeEmptyReasonCode = null;
  if (anchor.priceUsd == null) {
    balancedReason =
      "Balanced pick needs anchor price; anchor price unknown in seed data.";
    balancedCode = "ANCHOR_PRICE_UNKNOWN";
  } else {
    const low = anchor.priceUsd * (1 - config.balancedPriceBand);
    const high = anchor.priceUsd * (1 + config.balancedPriceBand);
    const inBand = scored.filter(
      (s) =>
        s.row.priceUsd != null &&
        s.row.priceUsd >= low &&
        s.row.priceUsd <= high,
    );
    const pool = inBand.length > 0 ? inBand : scored;
    const sorted = [...pool].sort((a, b) => b.score.value - a.score.value);
    const pick = sorted.find((s) => s.row.gtin !== best.row.gtin) ?? sorted[0];
    if (pick) {
      balancedCard = toCard(pick.row, pick.score.value, "balanced");
    }
  }

  const floor = Math.max(
    config.cheapestAbsoluteFloor,
    anchorScore.value - config.cheapestMinScoreFloorDelta,
  );
  const priced = scored.filter((s) => unitPricePer100g(s.row) != null);
  const cheapestPool = priced.filter((s) => s.score.value >= floor);
  const pool = cheapestPool.length > 0 ? cheapestPool : priced;
  let cheapestCard: AlternativeCard | null = null;
  let cheapestReason: string | null = null;
  let cheapestCode: AlternativeEmptyReasonCode = null;
  if (pool.length === 0) {
    cheapestReason = "No priced alternatives to compare unit economics.";
    cheapestCode = "NO_PRICED_ALTERNATIVES";
  } else {
    const winner = pool.reduce((a, b) => {
      const ua = unitPricePer100g(a.row);
      const ub = unitPricePer100g(b.row);
      if (ua == null || ub == null) {
        return a;
      }
      return ub < ua ? b : a;
    });
    cheapestCard = toCard(winner.row, winner.score.value, "cheapest");
    if (cheapestPool.length === 0) {
      cheapestReason =
        "No alternatives met the minimum quality floor; showing lowest unit price among priced items with a warning.";
      cheapestCode = "QUALITY_FLOOR_RELAXED";
    }
  }

  return {
    best_health: bestCard,
    balanced: slot(balancedCard, balancedReason, balancedCode),
    cheapest: slot(cheapestCard, cheapestReason, cheapestCode),
  };
}
