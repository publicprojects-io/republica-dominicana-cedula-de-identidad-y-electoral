// ==== republica-dominicana-cedula-de-identidad-y-electoral
function validateCompact(s) {
    // Format only: eleven digits. The Luhn check is not enforced here because some valid early
    // cédulas fail it; luhnCheckPasses exposes it as an advisory check instead.
    return checkDigits(s, [11]);
}
/**
 * True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
 * not a rejection: a few early numbers fail it and are still valid.
 *
 * @example
 * ```js
 * luhnCheckPasses("001-1391820-5"); // true
 * ```
 *
 * @param {string} value - The cédula as typed or stored, with or without separators.
 * @returns {boolean} Whether the Luhn check passes.
 * @throws {TypeError} when `value` is not a string.
 */
export function luhnCheckPasses(value) {
    // Strip the dashes, then run the standard Luhn check over all eleven digits.
    return luhnValid(compactUnchecked(requireString(value, "luhnCheckPasses")));
}
// TESTS
test("luhn is advisory", () => {
    // A number failing Luhn is still accepted by validate.
    assert.deepEqual(validate("001-1391820-4"), { valid: true });
    // The advisory check reports the Luhn failure.
    assert.equal(luhnCheckPasses("001-1391820-4"), false);
    assert.equal(luhnCheckPasses("001-1391820-5"), true);
    assert.equal(luhnCheckPasses(""), false);
    // @ts-expect-error: null is not a string.
    assert.throws(() => luhnCheckPasses(null), { name: "TypeError", message: /^luhnCheckPasses:/ });
});

test("covers worked cases", () => {
    assert.deepEqual(validate("0011391820"), { valid: false, error: "Length" });
});
