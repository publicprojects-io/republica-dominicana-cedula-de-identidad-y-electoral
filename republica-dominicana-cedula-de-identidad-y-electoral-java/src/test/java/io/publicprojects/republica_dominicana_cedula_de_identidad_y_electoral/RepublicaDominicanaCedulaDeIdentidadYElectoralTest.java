package io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral;

import static io.publicprojects.republica_dominicana_cedula_de_identidad_y_electoral.RepublicaDominicanaCedulaDeIdentidadYElectoral.*;
import static org.junit.jupiter.api.Assertions.*;

import java.util.Arrays;
import java.util.List;
import java.util.Optional;
import java.util.stream.Stream;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;

class RepublicaDominicanaCedulaDeIdentidadYElectoralTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    static Stream<Object[]> worked() {
        return Stream.of(
            new Object[] {"001-1391820-5", null},
            new Object[] {"001-1391820-4", null},
            new Object[] {"0011391820", ErrorKind.LENGTH},
            new Object[] {"\u00a701-1391820-5", ErrorKind.CHARACTERS});
    }

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    static void expect(String value, ErrorKind expected) {
        assertEquals(Optional.ofNullable(expected), validate(value), value);
    }

    @Test
    void exampleIsValidAndEveryConstructorAgrees() {
        expect("001-1391820-5", null);
        assertTrue(isValid("001-1391820-5"));
        RepublicaDominicanaCedulaDeIdentidadYElectoral id = parse("001-1391820-5");
        assertEquals(compact("001-1391820-5"), id.value());
        assertEquals("00113918205", id.value());
        assertEquals(id.value(), id.toString());
        assertEquals(Optional.of(id), tryParse("001-1391820-5"));
        assertEquals(id.hashCode(), tryParse("001-1391820-5").orElseThrow().hashCode());
        assertEquals(0, id.compareTo(parse("001-1391820-5")));
    }

    @ParameterizedTest
    @MethodSource("worked")
    void workedExamples(String value, ErrorKind expected) {
        expect(value, expected);
        assertEquals(expected == null, isValid(value));
        if (expected == null) {
            assertEquals(compact(value), parse(value).value());
        } else {
            IdentifierException thrown = assertThrows(IdentifierException.class, () -> parse(value));
            assertEquals(expected, thrown.kind());
            assertTrue(tryParse(value).isEmpty());
        }
    }

    @ParameterizedTest
    @MethodSource("worked")
    void compactIsIdempotent(String value, ErrorKind expected) {
        String once = compact(value);
        assertEquals(once, compact(once));
        expect(once, expected);
    }

    @Test
    void validationIsTotal() {
        String[] chars = "001-1391820-5".codePoints().mapToObj(Character::toString).toArray(String[]::new);
        for (int i = 0; i < chars.length; i++) {
            for (String replacement : List.of("\u00e9", "\u20ac", "\ud835\udfd8", "\u0000", "a", "Z", "-", " ")) {
                String[] copy = chars.clone();
                copy[i] = replacement;
                String value = String.join("", copy);
                assertDoesNotThrow(() -> validate(value));
                assertDoesNotThrow(() -> compact(value));
            }
        }
        for (int i = 0; i + 1 < chars.length; i++) {
            for (String replacement : List.of("\u00e9", "\u00df", "\u00d1", "\ud835\udfd8")) {
                String value = String.join("", Arrays.copyOfRange(chars, 0, i)) + replacement
                        + String.join("", Arrays.copyOfRange(chars, i + 2, chars.length));
                assertDoesNotThrow(() -> validate(value));
            }
        }
        for (int n = 0; n < 40; n++) {
            for (String c : List.of("0", "9", "A", "\u00e9", "\u20ac", "\u00a7")) {
                String value = c.repeat(n);
                assertDoesNotThrow(() -> validate(value));
            }
        }
        assertThrows(NullPointerException.class, () -> validate(null));
        assertThrows(NullPointerException.class, () -> compact(null));
        assertThrows(NullPointerException.class, () -> parse(null));
    }

    @Test
    void errorsNameTheRuleAndNeverEchoTheInput() {
        expect("\u00a701-1391820-5", ErrorKind.CHARACTERS);
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> parse("\u00a701-1391820-5"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertEquals(ErrorKind.CHARACTERS.description(), thrown.getMessage());
        assertFalse(thrown.getMessage().contains("\u00a7"));
        assertEquals("the check digit or check letter does not match", ErrorKind.CHECKSUM.description());
        assertEquals(
                List.of(ErrorKind.CHARACTERS, ErrorKind.LENGTH, ErrorKind.CHECKSUM, ErrorKind.DATE, ErrorKind.STRUCTURE),
                List.of(ErrorKind.values()));
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    @Test
    void luhnIsAdvisory() {
        // A number failing Luhn is still accepted by validate.
        expect("001-1391820-4", null);
        // The advisory check reports the Luhn failure.
        assertFalse(luhnCheckPasses("001-1391820-4"));
        // The documented example passes, while empty or non-digit strings fail.
        assertTrue(luhnCheckPasses("001-1391820-5"));
        assertFalse(luhnCheckPasses(""));
        assertFalse(luhnCheckPasses("001-1391820-A"));
        assertThrows(NullPointerException.class, () -> luhnCheckPasses(null));
    }

    @Test
    void coversWorkedCases() {
        expect("0011391820", ErrorKind.LENGTH);
    }
}
