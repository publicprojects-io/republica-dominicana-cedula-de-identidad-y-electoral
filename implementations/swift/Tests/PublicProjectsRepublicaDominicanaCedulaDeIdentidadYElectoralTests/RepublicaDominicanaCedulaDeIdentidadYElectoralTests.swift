import Foundation
import XCTest
import PublicProjectsRepublicaDominicanaCedulaDeIdentidadYElectoral

final class RepublicaDominicanaCedulaDeIdentidadYElectoralTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("001-1391820-5", nil),
        ("001-1391820-4", nil),
        ("0011391820", .length),
        ("§01-1391820-5", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(RepublicaDominicanaCedulaDeIdentidadYElectoral.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("001-1391820-5", nil)
        XCTAssertTrue(RepublicaDominicanaCedulaDeIdentidadYElectoral.isValid("001-1391820-5"))
        let id = try RepublicaDominicanaCedulaDeIdentidadYElectoral.parse("001-1391820-5")
        sameBytes(id.value, RepublicaDominicanaCedulaDeIdentidadYElectoral.compact("001-1391820-5"))
        sameBytes(id.value, "00113918205")
        sameBytes(id.description, id.value)
        XCTAssertEqual(RepublicaDominicanaCedulaDeIdentidadYElectoral("001-1391820-5"), id)
        XCTAssertEqual(RepublicaDominicanaCedulaDeIdentidadYElectoral(id.description), id)
        XCTAssertEqual(try RepublicaDominicanaCedulaDeIdentidadYElectoral.parse(RepublicaDominicanaCedulaDeIdentidadYElectoral.compact("001-1391820-5")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try RepublicaDominicanaCedulaDeIdentidadYElectoral.parse(RepublicaDominicanaCedulaDeIdentidadYElectoral.compact("001-1391820-5"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"00113918205\"]")
        XCTAssertEqual(try JSONDecoder().decode([RepublicaDominicanaCedulaDeIdentidadYElectoral].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([RepublicaDominicanaCedulaDeIdentidadYElectoral].self, from: Data("[\"§01-1391820-5\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(RepublicaDominicanaCedulaDeIdentidadYElectoral.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(RepublicaDominicanaCedulaDeIdentidadYElectoral(value) == nil, want != nil)
            do {
                let id = try RepublicaDominicanaCedulaDeIdentidadYElectoral.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, RepublicaDominicanaCedulaDeIdentidadYElectoral.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = RepublicaDominicanaCedulaDeIdentidadYElectoral.compact(value)
            sameBytes(RepublicaDominicanaCedulaDeIdentidadYElectoral.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("001-1391820-5".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = RepublicaDominicanaCedulaDeIdentidadYElectoral.validate(value)
                _ = RepublicaDominicanaCedulaDeIdentidadYElectoral.compact(value)
                _ = RepublicaDominicanaCedulaDeIdentidadYElectoral(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = RepublicaDominicanaCedulaDeIdentidadYElectoral.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = RepublicaDominicanaCedulaDeIdentidadYElectoral.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = RepublicaDominicanaCedulaDeIdentidadYElectoral.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = RepublicaDominicanaCedulaDeIdentidadYElectoral.validate("§01-1391820-5")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testLuhnIsAdvisory() {
        // A number failing Luhn is still accepted by validate.
        expect("001-1391820-4", nil)
        // The advisory check reports the Luhn failure.
        XCTAssertFalse(RepublicaDominicanaCedulaDeIdentidadYElectoral.luhnCheckPasses("001-1391820-4"))
        // The documented example passes, while empty or non-digit strings fail.
        XCTAssertTrue(RepublicaDominicanaCedulaDeIdentidadYElectoral.luhnCheckPasses("001-1391820-5"))
        XCTAssertFalse(RepublicaDominicanaCedulaDeIdentidadYElectoral.luhnCheckPasses(""))
        XCTAssertFalse(RepublicaDominicanaCedulaDeIdentidadYElectoral.luhnCheckPasses("001-1391820-A"))
    }

    func testCoversWorkedCases() {
        expect("0011391820", .length)
    }
}
