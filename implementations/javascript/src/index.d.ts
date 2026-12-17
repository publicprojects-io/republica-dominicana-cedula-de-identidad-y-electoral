/**
 * # Identity and Electoral Card — Dominican Republic
 *
 * Validate the Identity and Electoral Card of Dominican Republic (Cédula de Identidad y Electoral).
 *
 * Eleven digits, usually written 3-7-1 (001-1391820-5): a three-digit issuing office, a seven-digit
 * sequence and a check digit computed with the Luhn algorithm over all eleven digits. A few early
 * numbers fail the check and are still valid, so treat a Luhn failure as a warning, not a
 * rejection.
 *
 * **Where to find it:** Printed on the cédula issued by the Junta Central Electoral, and used to
 * vote, to open a bank account and as the personal tax number.
 *
 * | | |
 * |---|---|
 * | Country | Dominican Republic (República Dominicana), ISO 3166 code `DO` |
 * | Identifier | Identity and Electoral Card |
 * | Native name | Cédula de Identidad y Electoral |
 * | Check digit | none published; format rules only |
 *
 * ## Format
 *
 * Eleven digits, usually written 3-7-1 (001-1391820-5): a three-digit issuing office, a seven-digit
 * sequence and a check digit computed with the Luhn algorithm over all eleven digits. A few early
 * numbers fail the check and are still valid, so treat a Luhn failure as a warning, not a
 * rejection.
 *
 * ## Validation rules
 *
 * Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The check
 * is a Luhn check over all eleven digits, but a few early numbers fail it and are still valid, so
 * `validate` checks only the characters and the length; call `luhnCheckPasses` to apply the check
 * as a warning.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, RepublicaDominicanaCedulaDeIdentidadYElectoral } from "@publicprojects/republica-dominicana-cedula-de-identidad-y-electoral-with-javascript";
 *
 * validate("001-1391820-5"); // { valid: true }
 * RepublicaDominicanaCedulaDeIdentidadYElectoral.parse("001-1391820-5").value; // "00113918205"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate
 * `republica-dominicana-cedula-de-identidad-y-electoral`: same rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * @packageDocumentation
 */

/**
 * The rule an identifier broke. The kinds are the same in every identifier package of this
 * family, and match the Rust crates' `Error` variants.
 */
export type ErrorKind = "Characters" | "Length" | "Checksum" | "Date" | "Structure";

/** The result of {@link validate}: valid, or invalid with the first rule broken. */
export type ValidationResult =
    | { readonly valid: true }
    | { readonly valid: false; readonly error: ErrorKind };

/**
 * A short lower-case description of each {@link ErrorKind}, the same text as the Rust crate's
 * `Display`. It never contains any part of the input.
 */
export declare const ERROR_MESSAGES: {
    readonly Characters: "characters that cannot appear in this identifier";
    readonly Length: "the wrong number of characters";
    readonly Checksum: "the check digit or check letter does not match";
    readonly Date: "an embedded date that is not a real calendar date";
    readonly Structure: "a structural rule of the scheme is broken";
};

/**
 * Thrown by {@link RepublicaDominicanaCedulaDeIdentidadYElectoral.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 */
export declare class IdentifierError extends Error {
    /** The rule the value broke. */
    readonly kind: ErrorKind;
    /** @param kind - The rule the value broke. */
    constructor(kind: ErrorKind);
}

/**
 * Validates a Identity and Electoral Card (Dominican Republic): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("001-1391820-5"); // { valid: true }
 * validate("§01-1391820-5"); // { valid: false, error: "Characters" }
 * ```
 */
export declare function validate(value: string): ValidationResult;

/**
 * True when {@link validate} accepts the identifier.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 */
export declare function isValid(value: string): boolean;

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("001-1391820-5"); // "00113918205"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Identity and Electoral Card (Dominican Republic) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link RepublicaDominicanaCedulaDeIdentidadYElectoral.parse} or {@link RepublicaDominicanaCedulaDeIdentidadYElectoral.tryParse}.
 */
export declare class RepublicaDominicanaCedulaDeIdentidadYElectoral {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): RepublicaDominicanaCedulaDeIdentidadYElectoral;
    /**
     * Like {@link RepublicaDominicanaCedulaDeIdentidadYElectoral.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): RepublicaDominicanaCedulaDeIdentidadYElectoral | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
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
 * @param value - The cédula as typed or stored, with or without separators.
 * @returns Whether the Luhn check passes.
 * @throws TypeError when `value` is not a string.
 */
export declare function luhnCheckPasses(value: string): boolean;
