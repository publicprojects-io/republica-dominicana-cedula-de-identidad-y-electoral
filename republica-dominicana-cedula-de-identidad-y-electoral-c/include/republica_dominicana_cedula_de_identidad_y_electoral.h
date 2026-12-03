/**
 * @file republica_dominicana_cedula_de_identidad_y_electoral.h
 * @brief Validate the Identity and Electoral Card of Dominican Republic (Cédula de Identidad y
 *     Electoral).
 *
 * Eleven digits, usually written 3-7-1 (001-1391820-5): a three-digit issuing office, a seven-digit
 * sequence and a check digit computed with the Luhn algorithm over all eleven digits. A few early
 * numbers fail the check and are still valid, so treat a Luhn failure as a warning, not a
 * rejection.
 *
 * Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The check
 * is a Luhn check over all eleven digits, but a few early numbers fail it and are still valid, so
 * `validate` checks only the characters and the length; call
 * `republica_dominicana_cedula_de_identidad_y_electoral_luhn_check_passes` to apply the check as a
 * warning.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHARACTERS: a character outside the
 *   identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a
 *   symbol.
 * - REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_LENGTH: too few or too many characters
 *   once separators are removed.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate
 * republica-dominicana-cedula-de-identidad-y-electoral: same rules, same error kinds, same worked
 * examples. The contract is in spec/index.md.
 */
#ifndef REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_H
#define REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK, or why the
 * identifier failed (which rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with
 * republica_dominicana_cedula_de_identidad_y_electoral_describe(); the description never contains
 * any part of the input, so it is safe to log.
 */
typedef enum republica_dominicana_cedula_de_identidad_y_electoral_result {
    /** Every rule passes: the value is well formed. */
    REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. Never reported by this identifier;
     * it exists so that every identifier package has the same error kinds.
     */
    REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. Never reported by this
     * identifier; it exists so that every identifier package has the same error kinds.
     */
    REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). Never reported by this identifier; it exists so that every identifier
     * package has the same error kinds.
     */
    REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_STRUCTURE = 5,
} republica_dominicana_cedula_de_identidad_y_electoral_result;

/**
 * The size of republica_dominicana_cedula_de_identidad_y_electoral_value::compact: longer than the
 * compact form of any valid value.
 */
#define REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_VALUE_CAPACITY 64

/**
 * A Identity and Electoral Card (Dominican Republic) that has passed
 * republica_dominicana_cedula_de_identidad_y_electoral_validate(), held in its compact form. Make
 * one with republica_dominicana_cedula_de_identidad_y_electoral_parse(); two spellings of one
 * identifier give equal compact strings (compare them with strcmp).
 */
typedef struct republica_dominicana_cedula_de_identidad_y_electoral_value {
    /** The compact form, NUL-terminated. */
    char compact[REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_VALUE_CAPACITY];
} republica_dominicana_cedula_de_identidad_y_electoral_value;

/**
 * Validates a Identity and Electoral Card (Dominican Republic). The value is first reduced to its
 * compact form (see republica_dominicana_cedula_de_identidad_y_electoral_compact()); the rules then
 * run in order and the first one broken is returned. A passing value is well formed; it is not
 * proof that the identifier was issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHARACTERS.
 * @return REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK when every rule passes, otherwise
 *     the kind of the first rule broken.
 */
republica_dominicana_cedula_de_identidad_y_electoral_result republica_dominicana_cedula_de_identidad_y_electoral_validate(const char *value);

/**
 * True when republica_dominicana_cedula_de_identidad_y_electoral_validate() returns
 * REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool republica_dominicana_cedula_de_identidad_y_electoral_is_valid(const char *value);

/**
 * As republica_dominicana_cedula_de_identidad_y_electoral_validate(), for a string given by its
 * bytes and length rather than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHARACTERS.
 * @param length The number of bytes.
 */
republica_dominicana_cedula_de_identidad_y_electoral_result republica_dominicana_cedula_de_identidad_y_electoral_validate_n(const char *value, size_t length);

/**
 * True when republica_dominicana_cedula_de_identidad_y_electoral_validate_n() returns
 * REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool republica_dominicana_cedula_de_identidad_y_electoral_is_valid_n(const char *value, size_t length);

/**
 * Writes the form that is validated and stored. The identifier with its separators (space, dot,
 * dash, slash) removed; nothing else is touched. It never fails: validation, not normalization,
 * decides whether a value is acceptable. Applying it twice gives the same result as applying it
 * once.
 *
 * It behaves like snprintf: it returns the length of the whole compact form (without the NUL)
 * and, when out_size is not zero, writes as much of it as fits in out_size - 1 bytes followed by
 * a NUL. The result was cut short exactly when the return value is out_size or more; a cut may
 * fall inside a multi-byte character. Nothing is written when out_size is zero.
 *
 * @param value    A NUL-terminated string; NULL compacts to the empty string.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t republica_dominicana_cedula_de_identidad_y_electoral_compact(const char *value, char *out, size_t out_size);

/**
 * As republica_dominicana_cedula_de_identidad_y_electoral_compact(), for a string given by its
 * bytes and length rather than NUL-terminated. A NUL
 * byte in the value is kept in the compact form like any other non-separator byte, so use the
 * returned length rather than strlen on the result.
 *
 * @param value    The bytes of the string; NULL compacts to the empty string.
 * @param length   The number of bytes.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t republica_dominicana_cedula_de_identidad_y_electoral_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as republica_dominicana_cedula_de_identidad_y_electoral_validate() does and,
 * when it is valid, keeps its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHARACTERS).
 * @param out   Receives the compact form when the result is
 *              REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK, and the empty string
 * otherwise; NULL is rejected as REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_CHARACTERS.
 * @return The same result as republica_dominicana_cedula_de_identidad_y_electoral_validate().
 */
republica_dominicana_cedula_de_identidad_y_electoral_result republica_dominicana_cedula_de_identidad_y_electoral_parse(const char *value, republica_dominicana_cedula_de_identidad_y_electoral_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_OK). It
 * never contains any part of the input.
 *
 * @param result A republica_dominicana_cedula_de_identidad_y_electoral_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *republica_dominicana_cedula_de_identidad_y_electoral_describe(republica_dominicana_cedula_de_identidad_y_electoral_result result);

/**
 * As luhn_check_passes(), for a string given by its bytes and length rather than NUL-terminated,
 * so embedded NUL bytes are checked rather than terminating early. False for NULL.
 */
bool republica_dominicana_cedula_de_identidad_y_electoral_luhn_check_passes_n(const char *value, size_t length);

/**
 * True when the cédula (a NUL-terminated string), separators ignored, passes the Luhn check. A
 * failure is a warning, not a rejection: a few early numbers fail it and are still valid. False
 * for NULL.
 */
bool republica_dominicana_cedula_de_identidad_y_electoral_luhn_check_passes(const char *value);

#ifdef __cplusplus
}
#endif

#endif /* REPUBLICA_DOMINICANA_CEDULA_DE_IDENTIDAD_Y_ELECTORAL_H */
