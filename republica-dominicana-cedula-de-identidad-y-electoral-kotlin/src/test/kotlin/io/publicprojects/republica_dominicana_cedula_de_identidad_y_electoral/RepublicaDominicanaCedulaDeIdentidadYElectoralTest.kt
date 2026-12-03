package io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral

import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.RepublicaDominicanaCedulaDeIdentidadYElectoral.Companion.compact
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.RepublicaDominicanaCedulaDeIdentidadYElectoral.Companion.isValid
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.RepublicaDominicanaCedulaDeIdentidadYElectoral.Companion.luhnCheckPasses
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.RepublicaDominicanaCedulaDeIdentidadYElectoral.Companion.parse
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.RepublicaDominicanaCedulaDeIdentidadYElectoral.Companion.parseOrNull
import io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.RepublicaDominicanaCedulaDeIdentidadYElectoral.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class RepublicaDominicanaCedulaDeIdentidadYElectoralTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "001-1391820-5" to null,
            "001-1391820-4" to null,
            "0011391820" to ErrorKind.LENGTH,
            "\u00a701-1391820-5" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("001-1391820-5", null)
        assertTrue(isValid("001-1391820-5"))
        val id = parse("001-1391820-5")
        assertEquals(compact("001-1391820-5"), id.value)
        assertEquals("00113918205", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("001-1391820-5"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("001-1391820-5")).hashCode())
        assertEquals(0, id.compareTo(parse("001-1391820-5")))
    }

    @Test
    fun workedExamples() {
        for ((value, expected) in worked) {
            expect(value, expected)
            assertEquals(expected == null, isValid(value), value)
            if (expected == null) {
                assertEquals(compact(value), parse(value).value, value)
            } else {
                val thrown = assertFailsWith<IdentifierException>(value) { parse(value) }
                assertEquals(expected, thrown.kind, value)
                assertNull(parseOrNull(value), value)
            }
        }
    }

    @Test
    fun compactIsIdempotent() {
        for ((value, expected) in worked) {
            val once = compact(value)
            assertEquals(once, compact(once), value)
            expect(once, expected)
        }
    }

    @Test
    fun validationIsTotal() {
        val chars = "001-1391820-5".codePoints().toArray().map { String(Character.toChars(it)) }
        for (i in chars.indices) {
            for (replacement in listOf("\u00e9", "\u20ac", "\ud835\udfd8", "\u0000", "a", "Z", "-", " ")) {
                val value = chars.toMutableList().also { it[i] = replacement }.joinToString("")
                validate(value)
                compact(value)
            }
        }
        for (i in 0 until chars.size - 1) {
            for (replacement in listOf("\u00e9", "\u00df", "\u00d1", "\ud835\udfd8")) {
                val value = chars.subList(0, i).joinToString("") + replacement +
                    chars.subList(i + 2, chars.size).joinToString("")
                validate(value)
            }
        }
        for (n in 0 until 40) {
            for (c in listOf("0", "9", "A", "\u00e9", "\u20ac", "\u00a7")) {
                validate(c.repeat(n))
            }
        }
    }

    @Test
    fun errorsNameTheRuleAndNeverEchoTheInput() {
        expect("\u00a701-1391820-5", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a701-1391820-5") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertEquals(ErrorKind.CHARACTERS.description, thrown.message)
        assertFalse(assertNotNull(thrown.message).contains("\u00a7"))
        assertEquals("the check digit or check letter does not match", ErrorKind.CHECKSUM.description)
        assertEquals(
            listOf(ErrorKind.CHARACTERS, ErrorKind.LENGTH, ErrorKind.CHECKSUM, ErrorKind.DATE, ErrorKind.STRUCTURE),
            ErrorKind.entries.toList(),
        )
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    @Test
    fun luhnIsAdvisory() {
        // A number failing Luhn is still accepted by validate.
        expect("001-1391820-4", null)
        // The advisory check reports the Luhn failure.
        assertFalse(luhnCheckPasses("001-1391820-4"))
        // The documented example passes, while empty or non-digit strings fail.
        assertTrue(luhnCheckPasses("001-1391820-5"))
        assertFalse(luhnCheckPasses(""))
        assertFalse(luhnCheckPasses("001-1391820-A"))
    }

    @Test
    fun coversWorkedCases() {
        expect("0011391820", ErrorKind.LENGTH)
    }
}
