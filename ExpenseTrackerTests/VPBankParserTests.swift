import XCTest
@testable import ExpenseTracker

final class VPBankParserTests: XCTestCase {
    func testParsesSampleNotification() throws {
        let fixedDate = Date(timeIntervalSince1970: 1_800_000_000)
        let payload = NotificationPayload(
            bank: .vpbank,
            title: "- 2,000 đ",
            subtitle: "Tài khoản: 03*****21",
            body: "Số dư: 1,011,846 đ...",
            date: fixedDate,
            receivedAt: fixedDate
        )

        let parsed = try XCTUnwrap(VPBankParser().parse(payload))
        XCTAssertEqual(parsed.bank, .vpbank)
        XCTAssertEqual(parsed.direction, .debit)
        XCTAssertEqual(parsed.amount, Decimal(2000))
        XCTAssertEqual(parsed.balanceAfter, Decimal(1011846))
        XCTAssertEqual(parsed.accountMasked, "03*****21")
        XCTAssertEqual(parsed.note, "")
        XCTAssertEqual(parsed.occurredAt, fixedDate)
    }

    func testParsesNoteWhenPresent() throws {
        let payload = NotificationPayload(
            bank: .vpbank,
            title: "- 2,000 đ",
            subtitle: "Tài khoản: 03*****21",
            body: "Số dư: 1,011,846 đ\nLUU TRUNG KIEN chuyen tien"
        )

        let parsed = try XCTUnwrap(VPBankParser().parse(payload))
        XCTAssertEqual(parsed.note, "LUU TRUNG KIEN chuyen tien")
    }

    func testParsesCreditNotification() throws {
        let payload = NotificationPayload(
            bank: .vpbank,
            title: "+ 10,000 đ",
            subtitle: "Tài khoản: 03*****21",
            body: "Số dư: 1,021,846 đ"
        )

        let parsed = try XCTUnwrap(VPBankParser().parse(payload))
        XCTAssertEqual(parsed.direction, .credit)
        XCTAssertEqual(parsed.amount, Decimal(10000))
        XCTAssertEqual(parsed.balanceAfter, Decimal(1021846))
    }

    func testIgnoresMarketingNotification() {
        let payload = NotificationPayload(
            bank: .vpbank,
            title: "VPBank NEO",
            body: "Mời bạn tham gia chương trình ưu đãi hoàn tiền."
        )

        XCTAssertNil(VPBankParser().parse(payload))
    }
}
