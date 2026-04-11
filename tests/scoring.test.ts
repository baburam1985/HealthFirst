import { describe, expect, it } from "vitest";
import { findProduct } from "../src/catalog/loadCatalog.js";
import { SCORING_MODEL_VERSION, scoreProduct } from "../src/scoring.js";

describe("ScoringModel v1", () => {
  it("scores whole wheat crackers higher than HFCS buttery crackers", () => {
    const a = findProduct("walmart", "0000000001001");
    const b = findProduct("walmart", "0000000001002");
    if (a == null || b == null) {
      throw new Error("expected catalog fixtures for walmart GTINs");
    }
    const sa = scoreProduct(a, a.categoryId);
    const sb = scoreProduct(b, b.categoryId);
    expect(sa.scoringModelVersion).toBe(SCORING_MODEL_VERSION);
    expect(sa.value).toBeGreaterThan(sb.value);
  });

  it("matches golden fixture for unsweetened almond milk", () => {
    const row = findProduct("costco", "0000000002001");
    if (row == null) {
      throw new Error("expected catalog fixture for costco almond milk");
    }
    const s = scoreProduct(row, row.categoryId);
    expect(s.value).toBe(77);
  });

  it("matches golden fixture for sugary flavored almond milk", () => {
    const row = findProduct("costco", "0000000002002");
    if (row == null) {
      throw new Error("expected catalog fixture for flavored almond milk");
    }
    const s = scoreProduct(row, row.categoryId);
    expect(s.value).toBe(64);
  });
});
