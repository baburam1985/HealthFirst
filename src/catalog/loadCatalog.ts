import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import type { CatalogRow, RetailerId } from "../types.js";

const __dirname = dirname(fileURLToPath(import.meta.url));
const rows = JSON.parse(
  readFileSync(join(__dirname, "seed.json"), "utf8"),
) as CatalogRow[];

export function listCatalog(): CatalogRow[] {
  return rows;
}

export function findProduct(
  retailerId: RetailerId,
  gtin: string,
): CatalogRow | undefined {
  return rows.find((r) => r.retailerId === retailerId && r.gtin === gtin);
}

export function listByRetailerCategory(
  retailerId: RetailerId,
  categoryId: string,
  excludeGtin?: string,
): CatalogRow[] {
  return rows.filter(
    (r) =>
      r.retailerId === retailerId &&
      r.categoryId === categoryId &&
      r.gtin !== excludeGtin,
  );
}

export function listByRetailerCategories(
  retailerId: RetailerId,
  categoryIds: readonly string[],
  excludeGtin?: string,
): CatalogRow[] {
  const allowed = new Set(categoryIds);
  return rows.filter(
    (r) =>
      r.retailerId === retailerId &&
      allowed.has(r.categoryId) &&
      r.gtin !== excludeGtin,
  );
}
