import { describe, expect, it } from "vitest";
import { formatEuros } from "./format";

// fr-FR uses a narrow no-break space (U+202F) as thousands separator
// and a no-break space (U+00A0) before the currency symbol.
const normalize = (s: string) => s.replace(/[  ]/g, " ");

describe("formatEuros", () => {
  it("formats cents as euros", () => {
    expect(normalize(formatEuros(65000))).toBe("650,00 €");
  });

  it("formats thousands and cents", () => {
    expect(normalize(formatEuros(123456))).toBe("1 234,56 €");
  });

  it("formats zero and negative amounts", () => {
    expect(normalize(formatEuros(0))).toBe("0,00 €");
    expect(normalize(formatEuros(-1550))).toBe("-15,50 €");
  });

  it("rejects non-integer amounts", () => {
    expect(() => formatEuros(10.5)).toThrow(TypeError);
  });
});
