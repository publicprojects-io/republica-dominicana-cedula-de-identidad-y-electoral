/**
 * Validate the Identity and Electoral Card of Dominican Republic (Cédula de Identidad y Electoral).
 *
 * <p>Eleven digits, usually written 3-7-1 (001-1391820-5): a three-digit issuing office, a seven-digit
 * sequence and a check digit computed with the Luhn algorithm over all eleven digits. A few early
 * numbers fail the check and are still valid, so treat a Luhn failure as a warning, not a
 * rejection.
 *
 * <p>Eleven digits: a three-digit issuing office, a seven-digit sequence and a check digit. The check
 * is a Luhn check over all eleven digits, but a few early numbers fail it and are still valid, so
 * `validate` checks only the characters and the length; call `luhnCheckPasses` to apply the check
 * as a warning.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code republica-dominicana-cedula-de-identidad-y-electoral}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral;
