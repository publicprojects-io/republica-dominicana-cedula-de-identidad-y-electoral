package io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral

/**
 * A Identity and Electoral Card (Dominican Republic) that has passed validate, held in its compact
 * form; its companion object holds the functions that validate one.
 *
 * Eleven digits, usually written 3-7-1 (001-1391820-5): a three-digit issuing office, a seven-digit
 * sequence and a check digit computed with the Luhn algorithm over all eleven digits. A few early
 * numbers fail the check and are still valid, so treat a Luhn failure as a warning, not a
 * rejection.
 *
 * Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The check
 * is a Luhn check over all eleven digits, but a few early numbers fail it and are still valid, so
 * `validate` checks only the characters and the length; call `luhnCheckPasses` to apply the check
 * as a warning.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate
 * `republica-dominicana-cedula-de-identidad-y-electoral`: same rules, same error kinds, same worked
 * examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * RepublicaDominicanaCedulaDeIdentidadYElectoral.validate("001-1391820-5") // null
 * RepublicaDominicanaCedulaDeIdentidadYElectoral.parse("001-1391820-5").value // "00113918205"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class RepublicaDominicanaCedulaDeIdentidadYElectoral private constructor(val value: String) : Comparable<RepublicaDominicanaCedulaDeIdentidadYElectoral> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is RepublicaDominicanaCedulaDeIdentidadYElectoral && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: RepublicaDominicanaCedulaDeIdentidadYElectoral): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Identity and Electoral Card (Dominican Republic). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
         * - [ErrorKind.CHARACTERS]: a character outside the identifier's alphabet, such as a letter
         *   where only digits belong, a lower-case letter, or a symbol.
         * - [ErrorKind.LENGTH]: too few or too many characters once separators are removed.
         *
         * @param value the identifier as typed or stored, with or without separators
         * @return null when every rule passes, otherwise the first rule broken. A passing value is
         *     well formed; it is not proof that the identifier was issued.
         */
        @JvmStatic
        fun validate(value: String): ErrorKind? =
            // Separators are removed first, then the identifier's own rules run on what remains.
            validateCompact(compactUnchecked(value))

        /**
         * True when [validate] accepts the identifier.
         *
         * @param value the identifier as typed or stored
         */
        @JvmStatic
        fun isValid(value: String): Boolean = validate(value) == null

        /**
         * The identifier with its separators (space, dot, dash, slash) removed; nothing else is
         * touched.
         *
         * [validate] calls this first, and [RepublicaDominicanaCedulaDeIdentidadYElectoral] stores
         * its result. It never fails on a string: validation, not normalization, decides whether a
         * value is acceptable. Applying it twice gives the same result as applying it once.
         *
         * @param value the identifier as typed or stored
         * @return the compact form
         */
        @JvmStatic
        fun compact(value: String): String = compactUnchecked(value)

        /**
         * Validates the identifier and keeps its [compact] form.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier
         * @throws IdentifierException naming the first rule broken
         */
        @JvmStatic
        fun parse(value: String): RepublicaDominicanaCedulaDeIdentidadYElectoral {
            validate(value)?.let { throw IdentifierException(it) }
            return RepublicaDominicanaCedulaDeIdentidadYElectoral(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): RepublicaDominicanaCedulaDeIdentidadYElectoral? = if (isValid(value)) RepublicaDominicanaCedulaDeIdentidadYElectoral(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Format only: eleven digits. The Luhn check is not enforced here because some valid early
            // cédulas fail it; luhnCheckPasses exposes it as an advisory check instead.
            return checkDigits(s, 11)
        }
        /**
         * True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
         * not a rejection: a few early numbers fail it and are still valid.
         *
         * ```kotlin
         * val passes = luhnCheckPasses("001-1391820-5") // true
         * ```
         *
         * @param value the cédula, with or without separators
         * @return true when the eleven digits pass the Luhn check
         */
        @JvmStatic
        fun luhnCheckPasses(value: String): Boolean {
            // Strip the dashes, then run the standard Luhn check over all eleven digits.
            return luhnValid(compact(value))
        }

        /** Separators removed; see [compact]. */
        private fun compactUnchecked(value: String): String = stripSeparators(value)
    }
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no dependencies beyond the Kotlin standard library.

/** The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched. */
private fun stripSeparators(value: String): String =
    value.filter { it != ' ' && it != '.' && it != '-' && it != '/' }

/** True when [s] is non-empty and every character is an ASCII digit. */
private fun isDigits(s: String): Boolean = s.isNotEmpty() && s.all { it in '0'..'9' }

/**
 * Every character a digit (else [ErrorKind.CHARACTERS]), and one of the allowed [lengths] (else
 * [ErrorKind.LENGTH]); null when both hold.
 */
private fun checkDigits(s: String, vararg lengths: Int): ErrorKind? = when {
    !isDigits(s) -> ErrorKind.CHARACTERS
    s.length in lengths -> null
    else -> ErrorKind.LENGTH
}

/** True when [digits] (check digit last) passes the Luhn check (ISO/IEC 7812-1). */
private fun luhnValid(digits: String): Boolean {
    if (!isDigits(digits)) {
        return false
    }
    var sum = 0
    for (i in digits.indices) {
        var d = digits[digits.length - 1 - i] - '0'
        if (i % 2 == 1) {
            d *= 2
            if (d > 9) {
                d -= 9
            }
        }
        sum += d
    }
    return sum % 10 == 0
}
