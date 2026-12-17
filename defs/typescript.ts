// ==== republica-dominicana-cedula-de-identidad-y-electoral
function validateCompact(s: string): ErrorKind | null {
    // Format only: eleven digits. The Luhn check is not enforced here because some valid early
    // cédulas fail it; luhnCheckPasses exposes it as an advisory check instead.
    return checkDigits(s, [11]);
}
/**
 * True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
 * not a rejection: a few early numbers fail it and are still valid.
 *
 * @example
 * ```ts
 * luhnCheckPasses("001-1391820-5"); // true
 * ```
 */
export function luhnCheckPasses(value: string): boolean {
    // Strip the dashes, then run the standard Luhn check over all eleven digits.
    return luhnValid(compactUnchecked(requireString(value, "luhnCheckPasses")));
}
// TESTS
test("luhn is advisory", () => {
    // A number failing Luhn is still accepted by validate.
    expect(validate("001-1391820-4")).toEqual({ valid: true });
    // The advisory check reports the Luhn failure.
    expect(luhnCheckPasses("001-1391820-4")).toBe(false);
    expect(luhnCheckPasses("001-1391820-5")).toBe(true);
    expect(luhnCheckPasses("")).toBe(false);
    expect(() => luhnCheckPasses(null as unknown as string)).toThrow(/^luhnCheckPasses:/);
});

test("covers worked cases", () => {
    expect(validate("0011391820")).toEqual({ valid: false, error: "Length" });
});
