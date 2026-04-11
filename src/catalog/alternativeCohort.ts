import type {
  AlternativesCohortMeta,
  CatalogRow,
  RetailerId,
} from "../types.js";
import {
  listByRetailerCategories,
  listByRetailerCategory,
} from "./loadCatalog.js";
import { LEAF_TO_PARENT, leavesUnderParent } from "./taxonomy.js";

/** Minimum *other* SKUs in the leaf category before we skip parent expansion. */
const MIN_LEAF_COMPARABLES = 2;

export function resolveAlternativeCandidates(
  retailer: RetailerId,
  anchor: CatalogRow,
): { candidates: CatalogRow[]; cohort: AlternativesCohortMeta } {
  const leafRows = listByRetailerCategory(
    retailer,
    anchor.categoryId,
    anchor.gtin,
  );
  if (leafRows.length >= MIN_LEAF_COMPARABLES) {
    return {
      candidates: leafRows,
      cohort: {
        mode: "leaf",
        leafCategoryId: anchor.categoryId,
        parentCategoryId: null,
        thinLeaf: false,
        scopeNote: null,
      },
    };
  }

  const parentId = LEAF_TO_PARENT[anchor.categoryId];
  if (!parentId) {
    return {
      candidates: leafRows,
      cohort: {
        mode: "leaf",
        leafCategoryId: anchor.categoryId,
        parentCategoryId: null,
        thinLeaf: leafRows.length < MIN_LEAF_COMPARABLES,
        scopeNote:
          leafRows.length < MIN_LEAF_COMPARABLES
            ? "Few peer items in this category in the retailer seed catalog; alternative slots may be sparse."
            : null,
      },
    };
  }

  const siblingLeaves = leavesUnderParent(parentId);
  const parentPool = listByRetailerCategories(
    retailer,
    siblingLeaves,
    anchor.gtin,
  );

  if (parentPool.length > leafRows.length) {
    return {
      candidates: parentPool,
      cohort: {
        mode: "parent_fallback",
        leafCategoryId: anchor.categoryId,
        parentCategoryId: parentId,
        thinLeaf: false,
        scopeNote:
          "Thin assortment in this exact category; alternatives include other items in the broader group for this retailer (seed catalog).",
      },
    };
  }

  return {
    candidates: leafRows,
    cohort: {
      mode: "leaf",
      leafCategoryId: anchor.categoryId,
      parentCategoryId: parentId,
      thinLeaf: leafRows.length < MIN_LEAF_COMPARABLES,
      scopeNote:
        leafRows.length < MIN_LEAF_COMPARABLES
          ? "Few peer items in this category in the retailer seed catalog; broader taxonomy did not add more modeled SKUs for this retailer."
          : null,
    },
  };
}
