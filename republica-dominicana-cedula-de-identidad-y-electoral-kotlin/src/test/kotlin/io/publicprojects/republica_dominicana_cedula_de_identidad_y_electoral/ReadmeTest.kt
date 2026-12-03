// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNull
import kotlin.test.assertTrue

class ReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    fun tutorial1() {
        val typed = "001-1391820-5"
        if (RepublicaDominicanaCedulaDeIdentidadYElectoral.validate(typed) == null) {
            // Accept the value.
        }
        assertTrue(RepublicaDominicanaCedulaDeIdentidadYElectoral.isValid(typed))
    }

    /** README: 2. Tell the user what is wrong */
    @Test
    fun tutorial2() {
        fun message(error: ErrorKind): String = when (error) {
            ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
            ErrorKind.LENGTH -> "This number has the wrong number of characters."
            ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
            ErrorKind.DATE -> "The date of birth in this number is not a real date."
            ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
        }

        val error = RepublicaDominicanaCedulaDeIdentidadYElectoral.validate("\u00a701-1391820-5")
        assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
    }

    /** README: 3. Keep the validated value */
    @Test
    fun tutorial3() {
        val id = RepublicaDominicanaCedulaDeIdentidadYElectoral.parse("001-1391820-5")
        assertEquals("00113918205", id.value)
        assertEquals("stored 11 characters", "stored ${id.value.length} characters")
    }

    /** README: 4. Normalize before storing */
    @Test
    fun tutorial4() {
        assertEquals("00113918205", RepublicaDominicanaCedulaDeIdentidadYElectoral.compact("001-1391820-5"))
    }

    /** README: 5. Check many values at once */
    @Test
    fun tutorial5() {
        val inputs = listOf("001-1391820-5", "\u00a701-1391820-5", "")
        val accepted = inputs.filter { RepublicaDominicanaCedulaDeIdentidadYElectoral.isValid(it) }
        assertEquals(listOf("001-1391820-5"), accepted)

        val problems = inputs.mapNotNull { RepublicaDominicanaCedulaDeIdentidadYElectoral.validate(it) }
        assertEquals(2, problems.size)
    }

    /** README: 6. Catch an invalid value */
    @Test
    fun tutorial6() {
        val thrown = assertFailsWith<IdentifierException> { RepublicaDominicanaCedulaDeIdentidadYElectoral.parse("\u00a701-1391820-5") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertNull(RepublicaDominicanaCedulaDeIdentidadYElectoral.parseOrNull("\u00a701-1391820-5"))
    }
}
