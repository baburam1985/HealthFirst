import { ProductApiError } from "./types.js";

export function normalizeGtin(raw: string): string {
  const digits = raw.replace(/\D/g, "");
  if (digits.length === 12) {
    return digits.padStart(13, "0");
  }
  return digits;
}

export function assertValidGtin(gtin: string): void {
  if (!/^\d{8,14}$/.test(gtin)) {
    throw new ProductApiError("INVALID_GTIN", "GTIN must be 8–14 digits.", 422);
  }
}
