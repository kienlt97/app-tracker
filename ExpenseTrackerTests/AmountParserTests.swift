import XCTest
@testable import ExpenseTracker

final class AmountParserTests: XCTestCase {
    func testGroupedAmounts() {
        XCTAssertEqual(AmountParser.parse("2,000"), Decimal(2000))
        XCTAssertEqual(AmountParser.parse("1,011,846"), Decimal(1011846))
        XCTAssertEqual(AmountParser.parse("VND 125,000"), Decimal(125000))
        XCTAssertEqual(AmountParser.parse("2.000"), Decimal(2000))
        XCTAssertEqual(AmountParser.parse("1.011.846"), Decimal(1011846))
    }

    func testDecimalSeparators() {
        XCTAssertEqual(AmountParser.parse("2,50"), Decimal(string: "2.50"))
        XCTAssertEqual(AmountParser.parse("1.011.846,50"), Decimal(string: "1011846.50"))
        XCTAssertEqual(AmountParser.parse("1,011,846.50"), Decimal(string: "1011846.50"))
    }

    func testTrailingEllipsis() {
        XCTAssertEqual(AmountParser.parse("1,011,846 đ..."), Decimal(1011846))
    }

    func testNegativeAmount() {
        XCTAssertEqual(AmountParser.parse("-2,000"), Decimal(-2000))
    }

    func testInvalidInput() {
        XCTAssertNil(AmountParser.parse("không phải số"))
        XCTAssertNil(AmountParser.parse(""))
    }
}
