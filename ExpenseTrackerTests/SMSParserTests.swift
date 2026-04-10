import XCTest
@testable import ExpenseTracker

final class SMSParserTests: XCTestCase {

    let parser = SMSParserService.shared

    // MARK: - Test 1: Barq POS — SAR 10.00, Shafaq Cafe
    func test_barq_POS_shafaqCafe() {
        let sms = """
        شراء نقاط البيع
        بطاقة مدى: 2538**
        SAR 10.00 المبلغ
        رصيد المحفظة 114.38
        لدى Shafaq Cafe
        """
        let result = parser.parse(message: sms)
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.bank,          "barq")
        XCTAssertEqual(result?.amount,        10.00, accuracy: 0.001)
        XCTAssertEqual(result?.merchant,      "Shafaq Cafe")
        XCTAssertEqual(result?.categoryGuess, "food")
    }

    // MARK: - Test 2: Barq internet — SAR 39.10, MF WBJ
    func test_barq_internet_MFWBJ() {
        let sms = """
        شراء إنترنت
        بطاقة مدى: 2538**
        SAR 39.10 المبلغ
        لدى MF WBJ
        """
        let result = parser.parse(message: sms)
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.bank,          "barq")
        XCTAssertEqual(result?.amount,        39.10, accuracy: 0.001)
        XCTAssertEqual(result?.merchant,      "MF WBJ")
        XCTAssertEqual(result?.categoryGuess, "other")
    }

    // MARK: - Test 3: Al Rajhi Apple Pay — SAR 35, halaq aly, with timestamp
    func test_alrajhi_applePay_halaqAly() {
        let sms = """
        شراء
        عبر: مدى-ابل باي
        SAR 35
        halaq aly
        21:35 2/4/26
        """
        let result = parser.parse(message: sms)
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.bank,    "alrajhi")
        XCTAssertEqual(result?.amount,  35.0, accuracy: 0.001)
        XCTAssertEqual(result?.merchant, "Halaq Aly")
        XCTAssertNotNil(result?.date)
    }

    // MARK: - Test 4: Al Rajhi minimal — SAR 81, Beirut St
    func test_alrajhi_minimal_beirutSt() {
        let sms = """
        شراء
        SAR 81
        Beirut St
        """
        let result = parser.parse(message: sms)
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.bank,    "alrajhi")
        XCTAssertEqual(result?.amount,  81.0, accuracy: 0.001)
        XCTAssertEqual(result?.merchant, "Beirut St")
    }

    // MARK: - Test 5: Al Rajhi — SAR 21.75, ALBaik → food
    func test_alrajhi_ALBaik_food() {
        let sms = """
        شراء
        SAR 21.75
        ALBaik
        """
        let result = parser.parse(message: sms)
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.bank,          "alrajhi")
        XCTAssertEqual(result?.amount,        21.75, accuracy: 0.001)
        XCTAssertEqual(result?.categoryGuess, "food")
    }

    // MARK: - Test 6: Garbage → nil (no crash)
    func test_garbage_returnsNil() {
        let sms = "Your OTP is 4821. Do not share with anyone."
        XCTAssertNil(parser.parse(message: sms))
    }

    // MARK: - Test 7: Empty string → nil
    func test_emptyString_returnsNil() {
        XCTAssertNil(parser.parse(message: ""))
    }

    // MARK: - Test 8: MerchantCleaner normalization
    func test_merchantCleaner_normalization() {
        XCTAssertEqual(MerchantCleaner.normalize("ALBAIK"),  "albaik")
        XCTAssertEqual(MerchantCleaner.normalize("Albaik"),  "albaik")
        XCTAssertEqual(MerchantCleaner.normalize("AL Baik"), "al baik")
    }

    // MARK: - Test 9: CategoryGuesser
    func test_categoryGuesser() {
        XCTAssertEqual(CategoryGuesser.guess(from: "Albaik"),    "food")
        XCTAssertEqual(CategoryGuesser.guess(from: "Uber"),      "transport")
        XCTAssertEqual(CategoryGuesser.guess(from: "Pharmacy"),  "health")
        XCTAssertEqual(CategoryGuesser.guess(from: "RandomXYZ"), "other")
    }
}
