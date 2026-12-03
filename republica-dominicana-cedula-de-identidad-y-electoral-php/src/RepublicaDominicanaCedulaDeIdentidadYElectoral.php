<?php

declare(strict_types=1);

namespace PublicProjects\RepublicaDominicanaCedulaDeIdentidadYElectoral;

use JsonSerializable;
use Stringable;

/**
 * A Identity and Electoral Card (Dominican Republic) that has passed validate(), held in its
 * compact form, together with the static methods that validate one.
 *
 * Cédula de Identidad y Electoral (República Dominicana). Eleven digits: a three-digit issuing
 * office, a seven-digit sequence and a check digit. The check is a Luhn check over all eleven
 * digits, but a few early numbers fail it and are still valid, so `validate` checks only the
 * characters and the length; call `luhnCheckPasses` to apply the check as a warning.
 *
 * The constructor is private: the only ways to make a value are parse() and tryParse(), and both
 * validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * This package is the PHP twin of the Rust crate
 * republica-dominicana-cedula-de-identidad-y-electoral: same rules, same error kinds, same worked
 * examples. The contract is in spec/index.md.
 *
 * ```php
 * RepublicaDominicanaCedulaDeIdentidadYElectoral::validate('001-1391820-5'); // null
 * RepublicaDominicanaCedulaDeIdentidadYElectoral::parse('001-1391820-5')->value(); // '00113918205'
 * ```
 */
final class RepublicaDominicanaCedulaDeIdentidadYElectoral implements JsonSerializable, Stringable
{
    private function __construct(private readonly string $value)
    {
    }

    /**
     * Validates a Identity and Electoral Card (Dominican Republic). The value is first reduced to
     * its compact() form; the rules then run in order and the first one broken is returned. The
     * errors this identifier can report, in that order:
     *
     * - ErrorKind::Characters: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
     * - ErrorKind::Length: too few or too many characters once separators are removed.
     *
     * @param string $value the identifier as typed or stored, with or without separators
     * @return ErrorKind|null null when every rule passes, otherwise the first rule broken. A
     *     passing value is well formed; it is not proof that the identifier was issued.
     */
    public static function validate(string $value): ?ErrorKind
    {
        // Separators are removed first, then the identifier's own rules run on what remains.
        return self::validateCompact(self::compactUnchecked($value));
    }

    /**
     * True when validate() accepts the identifier.
     *
     * @param string $value the identifier as typed or stored
     */
    public static function isValid(string $value): bool
    {
        return self::validate($value) === null;
    }

    /**
     * The identifier with its separators (space, dot, dash, slash) removed; nothing else is
     * touched.
     *
     * validate() calls this first, and RepublicaDominicanaCedulaDeIdentidadYElectoral stores its result. It never fails on a string:
     * validation, not normalization, decides whether a value is acceptable. Applying it twice
     * gives the same result as applying it once.
     *
     * @param string $value the identifier as typed or stored
     */
    public static function compact(string $value): string
    {
        return self::compactUnchecked($value);
    }

    /**
     * Validates the identifier and keeps its compact() form.
     *
     * @param string $value the identifier as typed or stored
     * @throws IdentifierException naming the first rule broken
     */
    public static function parse(string $value): self
    {
        $error = self::validate($value);
        if ($error !== null) {
            throw new IdentifierException($error);
        }
        return new self(self::compactUnchecked($value));
    }

    /**
     * Like parse(), but returns null instead of throwing for an invalid value.
     *
     * @param string $value the identifier as typed or stored
     */
    public static function tryParse(string $value): ?self
    {
        return self::isValid($value) ? new self(self::compactUnchecked($value)) : null;
    }

    /**
     * The identifier in its compact() form.
     */
    public function value(): string
    {
        return $this->value;
    }

    /**
     * True when $other is a RepublicaDominicanaCedulaDeIdentidadYElectoral holding the same compact form.
     */
    public function equals(mixed $other): bool
    {
        return $other instanceof self && $other->value === $this->value;
    }

    /**
     * The compact() form, without separators.
     */
    public function __toString(): string
    {
        return $this->value;
    }

    /**
     * The compact() form, so json_encode() writes the identifier as a string.
     */
    public function jsonSerialize(): string
    {
        return $this->value;
    }

    // -----------------------------------------------------------------------------------------
    // The validator. It receives the compact form and applies the scheme's rules in order,
    // returning the first rule broken, or null when every rule passes. It returns exactly what
    // the Rust crate's validator returns for the same input.

    private static function validateCompact(string $s): ?ErrorKind
    {
        // Format only: eleven digits. The Luhn check is not enforced here because some valid early
        // cédulas fail it; luhnCheckPasses exposes it as an advisory check instead.
        return self::checkDigits($s, [11]);
    }

    /**
     * True when the cédula, separators ignored, passes the Luhn check. A failure is a warning, not
     * a rejection: a few early numbers fail it and are still valid.
     *
     * ```php
     * RepublicaDominicanaCedulaDeIdentidadYElectoral::luhnCheckPasses('001-1391820-5'); // true
     * ```
     *
     * @param string $value the cédula as typed or stored, with or without separators
     */
    public static function luhnCheckPasses(string $value): bool
    {
        // Strip the dashes, then run the standard Luhn check over all eleven digits.
        return self::luhnValid(self::compactUnchecked($value));
    }

    /**
     * Separators removed; see compact().
     */
    private static function compactUnchecked(string $value): string
    {
        return self::stripSeparators($value);
    }

    // -----------------------------------------------------------------------------------------
    // Private helpers. Each identifier package carries its own copy of the helpers it uses, so
    // the packages share no code and have no dependencies.

    /**
     * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
     */
    private static function stripSeparators(string $value): string
    {
        return str_replace([' ', '.', '-', '/'], '', $value);
    }

    /**
     * True when $s is non-empty and every byte is an ASCII digit.
     */
    private static function isDigits(string $s): bool
    {
        $n = strlen($s);
        if ($n === 0) {
            return false;
        }
        for ($i = 0; $i < $n; $i++) {
            $b = ord($s[$i]);
            if ($b < 0x30 || $b > 0x39) {
                return false;
            }
        }
        return true;
    }

    /**
     * Every byte a digit (else Characters), and one of the allowed lengths (else Length).
     *
     * @param list<int> $lengths
     */
    private static function checkDigits(string $s, array $lengths): ?ErrorKind
    {
        if (!self::isDigits($s)) {
            return ErrorKind::Characters;
        }
        if (!in_array(strlen($s), $lengths, true)) {
            return ErrorKind::Length;
        }
        return null;
    }

    /**
     * True when $digits (check digit last) passes the Luhn check (ISO/IEC 7812-1).
     */
    private static function luhnValid(string $digits): bool
    {
        if (!self::isDigits($digits)) {
            return false;
        }
        $sum = 0;
        $n = strlen($digits);
        for ($i = 0; $i < $n; $i++) {
            $d = ord($digits[$n - 1 - $i]) - 0x30;
            if ($i % 2 === 1) {
                $d *= 2;
                if ($d > 9) {
                    $d -= 9;
                }
            }
            $sum += $d;
        }
        return $sum % 10 === 0;
    }
}
