import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, RepublicaDominicanaCedulaDeIdentidadYElectoral, luhnCheckPasses, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["001-1391820-5", { valid: true }],
    ["001-1391820-4", { valid: true }],
    ["0011391820", { valid: false, error: "Length" }],
    ["§01-1391820-5", { valid: false, error: "Characters" }],
];

describe("@publicprojects/republica-dominicana-cedula-de-identidad-y-electoral-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("001-1391820-5")).toEqual({ valid: true });
        expect(isValid("001-1391820-5")).toBe(true);
        const id = RepublicaDominicanaCedulaDeIdentidadYElectoral.parse("001-1391820-5");
        expect(id.value).toBe(compact("001-1391820-5"));
        expect(id.value).toBe("00113918205");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(RepublicaDominicanaCedulaDeIdentidadYElectoral.tryParse("001-1391820-5")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(RepublicaDominicanaCedulaDeIdentidadYElectoral.parse(compact("001-1391820-5")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(RepublicaDominicanaCedulaDeIdentidadYElectoral.parse(value).value).toBe(compact(value));
        } else {
            expect(() => RepublicaDominicanaCedulaDeIdentidadYElectoral.parse(value)).toThrow(IdentifierError);
            try {
                RepublicaDominicanaCedulaDeIdentidadYElectoral.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(RepublicaDominicanaCedulaDeIdentidadYElectoral.tryParse(value)).toBeUndefined();
        }
    });

    test("compact is idempotent, and validating a value or its compact form agrees", () => {
        for (const [value] of WORKED) {
            const once = compact(value);
            expect(compact(once)).toBe(once);
            expect(validate(once)).toEqual(validate(value));
        }
    });

    test("validation is total: no string throws", () => {
        const example = [..."001-1391820-5"];
        for (let i = 0; i < example.length; i++) {
            for (const replacement of ["é", "€", "𝟘", "\u0000", "a", "Z", "-", " "]) {
                const chars = [...example];
                chars[i] = replacement;
                expect(() => validate(chars.join(""))).not.toThrow();
                expect(() => compact(chars.join(""))).not.toThrow();
            }
        }
        for (let i = 0; i + 1 < example.length; i++) {
            for (const replacement of ["é", "ß", "Ñ"]) {
                const chars = [...example];
                chars.splice(i, 2, replacement);
                expect(() => validate(chars.join(""))).not.toThrow();
            }
        }
        for (let n = 0; n < 40; n++) {
            for (const c of ["0", "9", "A", "é", "€", "§"]) {
                expect(() => validate(c.repeat(n))).not.toThrow();
            }
        }
        expect(() => validate("\ud800" + "001-1391820-5")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§01-1391820-5");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => RepublicaDominicanaCedulaDeIdentidadYElectoral.parse("§01-1391820-5")).toThrow(IdentifierError);
        try {
            RepublicaDominicanaCedulaDeIdentidadYElectoral.parse("§01-1391820-5");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(RepublicaDominicanaCedulaDeIdentidadYElectoral.tryParse("§01-1391820-5")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => RepublicaDominicanaCedulaDeIdentidadYElectoral.parse(undefined as unknown as string)).toThrow(/^RepublicaDominicanaCedulaDeIdentidadYElectoral\.parse:/);
        expect(() => RepublicaDominicanaCedulaDeIdentidadYElectoral.tryParse(undefined as unknown as string)).toThrow(/^RepublicaDominicanaCedulaDeIdentidadYElectoral\.tryParse:/);
    });
});

describe("@publicprojects/republica-dominicana-cedula-de-identidad-y-electoral-with-typescript: scheme-specific cases", () => {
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
});
