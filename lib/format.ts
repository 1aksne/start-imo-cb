const euroFormatter = new Intl.NumberFormat("fr-FR", {
  style: "currency",
  currency: "EUR",
});

/**
 * Formats an amount stored in cents (integer) as a French euro string.
 * Amounts are always stored in cents to avoid floating-point errors.
 */
export function formatEuros(cents: number): string {
  if (!Number.isInteger(cents)) {
    throw new TypeError(`Amount must be an integer number of cents, got ${cents}`);
  }
  return euroFormatter.format(cents / 100);
}
