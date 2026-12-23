import XCTest
@testable import ExpenseTracker

final class TechcombankParserTests: XCTestCase {
    func testParsesSampleNotification() throws {
        let fixedDate = Date(timeIntervalSince1970: 1_800_000_000)
        let payload = NotificationPayload(
            bank: .techcombank,
            title: "- VND 2,000",
            subtitle: "Tài khoản: 19075103880018",
            body: "Số dư: VND 125,000\nLUU TRUNG KIEN chuyen",
            date: fixedDate,
            receivedAt: fixedDate
        )

        let parsed = try XCTUnwrap(TechcombankParser().parse(payload))
        XCTAssertEqual(parsed.bank, .techcombank)
        XCTAssertEqual(parsed.direction, .debit)
        XCTAssertEqual(parsed.amount, Decimal(2000))
        XCTAssertEqual(parsed.balanceAfter, Decimal(125000))
        XCTAssertEqual(parsed.accountMasked, "••••0018")
        XCTAssertEqual(parsed.note, "LUU TRUNG KIEN chuyen")
        XCTAssertEqual(parsed.occurredAt, fixedDate)
    }

    func testParsesWhenAllContentIsInBody() throws {
        let payload = NotificationPayload(
            bank: .techcombank,
            title: "Techcombank",
            body: "- VND 150,000\nTài khoản: 19075103880018\nSố dư: VND 1,250,000\nQUAN CAFE",
            date: nil,
            receivedAt: Date(timeIntervalSince1970: 1_800_000_000)
        )

        let parsed = try XCTUnwrap(TechcombankParser().parse(payload))
        XCTAssertEqual(parsed.amount, Decimal(150000))
        XCTAssertEqual(parsed.balanceAfter, Decimal(1250000))
        XCTAssertEqual(parsed.accountMasked, "••••0018")
        XCTAssertEqual(parsed.note, "QUAN CAFE")
    }

    func testIgnoresOTPNotification() {
        let payload = NotificationPayload(
            bank: .techcombank,
            title: "Techcombank",
            body: "Ma OTP 123456 cho giao dich 2,000,000 VND. Khong chia se ma nay."
        )

        XCTAssertNil(TechcombankParser().parse(payload))
    }

    func testParsesCreditNotification() throws {
        let payload = NotificationPayload(
            bank: .techcombank,
            title: "+ VND 500,000",
            subtitle: "Tài khoản: 19075103880018",
            body: "Số dư: VND 1,750,000\nNGUYEN VAN A chuyen"
        )

        let parsed = try XCTUnwrap(TechcombankParser().parse(payload))
        XCTAssertEqual(parsed.direction, .credit)
        XCTAssertEqual(parsed.amount, Decimal(500000))
    }
}
