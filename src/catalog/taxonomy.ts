/** Leaf category id → parent cohort id (spec.md §8 — same leaf, then parent if sparse). */
export const LEAF_TO_PARENT: Readonly<Record<string, string>> = {
  crackers: "snacks",
  popcorn: "snacks",
  plant_milks: "dairy",
  yogurt: "dairy",
};

export function leavesUnderParent(parentId: string): readonly string[] {
  return Object.entries(LEAF_TO_PARENT)
    .filter(([, p]) => p === parentId)
    .map(([leaf]) => leaf);
}
