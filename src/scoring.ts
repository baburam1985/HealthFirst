import type { CatalogRow, ProductScore, ScoreBreakdown } from "./types.js";

export const SCORING_MODEL_VERSION = "ScoringModel v1";

function clamp(n: number, lo: number, hi: number): number {
  return Math.max(lo, Math.min(hi, n));
}

function scoreNutrients(n: CatalogRow["nutrition"]): {
  points: number;
  notes: string[];
} {
  let p = 0;
  const notes: string[] = [];
  const sodium = n.sodiumMg ?? 0;
  if (sodium >= 400) {
    p -= 18;
    notes.push("Very high sodium for a packaged snack serving.");
  } else if (sodium >= 250) {
    p -= 10;
    notes.push("Elevated sodium.");
  } else if (sodium > 0 && sodium < 120) {
    p += 4;
    notes.push("Lower sodium vs typical packaged foods.");
  }

  const sugar = n.addedSugarsG ?? 0;
  if (sugar >= 8) {
    p -= 14;
    notes.push("High added sugars.");
  } else if (sugar >= 4) {
    p -= 8;
    notes.push("Moderate added sugars.");
  }

  const sat = n.saturatedFatG ?? 0;
  if (sat >= 4) {
    p -= 10;
    notes.push("High saturated fat.");
  } else if (sat >= 2) {
    p -= 5;
  }

  const fiber = n.fiberG ?? 0;
  if (fiber >= 3) {
    p += 8;
    notes.push("Good fiber for the category.");
  } else if (fiber >= 1) {
    p += 3;
  }

  const protein = n.proteinG ?? 0;
  if (protein >= 10) {
    p += 8;
    notes.push("Strong protein for a snack serving.");
  } else if (protein >= 5) {
    p += 4;
  }

  return { points: p, notes };
}

function ingredientAdjustment(ingredients: string): {
  delta: number;
  notes: string[];
} {
  const lower = ingredients.toLowerCase();
  let delta = 0;
  const notes: string[] = [];
  const penalties: [RegExp, number, string][] = [
    [/high fructose corn syrup/, 12, "Contains HFCS."],
    [/artificial flavor/, 6, "Includes artificial flavors."],
    [/artificial color/, 6, "Includes artificial colors."],
    [/partially hydrogenated/, 15, "Contains partially hydrogenated oils."],
    [/palm oil/, 4, "Uses palm oil."],
    [/corn syrup/, 8, "Contains corn syrup."],
  ];
  for (const [re, pts, msg] of penalties) {
    if (re.test(lower)) {
      delta -= pts;
      notes.push(msg);
    }
  }
  const bonuses: [RegExp, number, string][] = [
    [/whole (wheat|grain)/, 4, "Whole grain emphasis."],
    [/organic/, 2, "Organic ingredients noted."],
  ];
  for (const [re, pts, msg] of bonuses) {
    if (re.test(lower)) {
      delta += pts;
      notes.push(msg);
    }
  }
  return { delta, notes };
}

export function scoreProduct(
  row: CatalogRow,
  categoryLabel: string,
): ProductScore {
  const nutrient = scoreNutrients(row.nutrition);
  const ing = ingredientAdjustment(row.ingredients);
  const base = 72;
  const nutrientComponent = nutrient.points;
  const ingredientDelta = ing.delta;
  const raw = base + nutrientComponent + ingredientDelta;
  const value = Math.round(clamp(raw, 0, 100));

  const penaltyMag = ingredientDelta < 0 ? -ingredientDelta : 0;
  const bonusMag = ingredientDelta > 0 ? ingredientDelta : 0;
  const breakdown: ScoreBreakdown = {
    nutrientComponent,
    ingredientPenalty: penaltyMag,
    positiveBonus: bonusMag,
    notes: [...nutrient.notes, ...ing.notes],
  };

  const rationale = `HealthFirst ${SCORING_MODEL_VERSION} for ${categoryLabel}: blends nutrients and ingredient heuristics; not medical advice.`;

  return {
    value,
    rationale,
    breakdown,
    scoringModelVersion: SCORING_MODEL_VERSION,
  };
}
