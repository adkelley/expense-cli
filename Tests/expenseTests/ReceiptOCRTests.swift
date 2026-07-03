import Foundation
import Testing

@testable import ExpenseOCR

private func totalAmount(from lines: [RecognizedReceiptLine], kind: ReceiptKind) -> Decimal? {
    ReceiptOCR.extractTotal(from: lines, kind: kind)?.amount
}

private func totalCurrency(from lines: [RecognizedReceiptLine], kind: ReceiptKind) -> String? {
    ReceiptOCR.extractTotal(from: lines, kind: kind)?.currency
}

private func airlineTotalAmount(from lines: [RecognizedReceiptLine]) -> Decimal? {
    ReceiptOCR.extractAirlineTotal(from: lines)?.amount
}

private func hotelTotalAmount(from lines: [RecognizedReceiptLine]) -> Decimal? {
    ReceiptOCR.extractHotelTotal(from: lines)?.amount
}

@Test func extractsTotalFromTotalLine() async throws {
    let lines = [
        RecognizedReceiptLine(text: "Total $12.45", confidence: 0.99)
    ]

    #expect(totalAmount(from: lines, kind: .restaurant) == Decimal(string: "12.45"))
    #expect(totalCurrency(from: lines, kind: .restaurant) == "USD")
}

@Test func extractsCurrencyFromMoneyLines() {
    #expect(ReceiptOCR.extractMoneyAmount(from: "Total $12.45")?.currency == "USD")
    #expect(ReceiptOCR.extractMoneyAmount(from: "Total 578.79 USD")?.currency == "USD")
    #expect(ReceiptOCR.extractMoneyAmount(from: "Total €12,34")?.currency == "EUR")
    #expect(ReceiptOCR.extractMoneyAmount(from: "Total ¥1200.00")?.currency == "JPY")
}

@Test func extractsJapaneseYenAmounts() {
    #expect(ReceiptOCR.extractMoneyAmount(from: "合計 ¥1,200")?.amount == Decimal(1200))
    #expect(ReceiptOCR.extractMoneyAmount(from: "合計 ￥1200")?.amount == Decimal(1200))
    #expect(ReceiptOCR.extractMoneyAmount(from: "TOTAL JPY 1200")?.amount == Decimal(1200))
    #expect(ReceiptOCR.extractMoneyAmount(from: "TOTAL 1,200 JPY")?.amount == Decimal(1200))

    #expect(ReceiptOCR.extractMoneyAmount(from: "合計 ¥1,200")?.currency == "JPY")
    #expect(ReceiptOCR.extractMoneyAmount(from: "合計 ￥1200")?.currency == "JPY")
    #expect(ReceiptOCR.extractMoneyAmount(from: "TOTAL JPY 1200")?.currency == "JPY")
    #expect(ReceiptOCR.extractMoneyAmount(from: "TOTAL 1,200 JPY")?.currency == "JPY")
}

@Test func parsesJapaneseConvenienceStoreReceiptLines() {
    let lines = [
        RecognizedReceiptLine(text: "wote", confidence: 0.2547287),
        RecognizedReceiptLine(text: "いいこと、いろいろ！", confidence: 0.3888903),
        RecognizedReceiptLine(text: "個ミニストップアプリ", confidence: 0.16255371),
        RecognizedReceiptLine(text: "HINIST0", confidence: 0.12550673),
        RecognizedReceiptLine(text: "成田空港第1ターミナル店", confidence: 0.35679027),
        RecognizedReceiptLine(text: "千葉県成田市三里塚御料牧場1番地", confidence: 0.92535615),
        RecognizedReceiptLine(text: "1", confidence: 0.37629446),
        RecognizedReceiptLine(text: "電話：0476-33-2900", confidence: 0.95656127),
        RecognizedReceiptLine(text: "領", confidence: 0.9881734),
        RecognizedReceiptLine(text: "収", confidence: 0.073874086),
        RecognizedReceiptLine(text: "2022年5月21日（土）17:01", confidence: 0.9457077),
        RecognizedReceiptLine(text: "テンネンス550ML.", confidence: 0.21619909),
        RecognizedReceiptLine(text: "軽：軽減税率対象商品", confidence: 0.24733838),
        RecognizedReceiptLine(text: "E：軽減税率対象商品（店内飲食）", confidence: 0.21169521),
        RecognizedReceiptLine(text: "外税", confidence: 0.9822044),
        RecognizedReceiptLine(text: "：8%对象額", confidence: 0.873902),
        RecognizedReceiptLine(text: "外税", confidence: 0.97764605),
        RecognizedReceiptLine(text: "8%", confidence: 0.59596413),
        RecognizedReceiptLine(text: "¥100軽", confidence: 0.27153534),
        RecognizedReceiptLine(text: "·100", confidence: 0.65552783),
        RecognizedReceiptLine(text: "78", confidence: 0.45627028),
        RecognizedReceiptLine(text: "合おお", confidence: 0.08467628),
        RecognizedReceiptLine(text: "預", confidence: 0.04368084),
        RecognizedReceiptLine(text: "香り釣", confidence: 0.06805735),
        RecognizedReceiptLine(text: "レジ 1-5931-04", confidence: 0.46399167),
        RecognizedReceiptLine(text: "·108", confidence: 0.64641863),
        RecognizedReceiptLine(text: "¥10,000", confidence: 0.53374046),
        RecognizedReceiptLine(text: "·9,892", confidence: 0.54318964),
        RecognizedReceiptLine(text: "118なみき", confidence: 0.38681844),
    ]

    #expect(ReceiptOCR.extractKind(from: lines) == .restaurant)
    #expect(ReceiptOCR.extractDate(from: lines) == "2022-05-21")
    #expect(ReceiptOCR.extractTime(from: lines) == "17:01")
    #expect(totalAmount(from: lines, kind: .restaurant) == Decimal(108))
    #expect(totalCurrency(from: lines, kind: .restaurant) == "JPY")
}

@Test func parsesJapaneseBakeryReceiptLines() {
    let lines = [
        RecognizedReceiptLine(text: "GRANSTA TOKYO", confidence: 0.33033392),
        RecognizedReceiptLine(text: "デイジイグランスタ東京店", confidence: 0.19166687),
        RecognizedReceiptLine(text: "東京都千代田区丸の内1－9－1", confidence: 0.5324924),
        RecognizedReceiptLine(text: "JR東京駅八重洲北口内1階改札内", confidence: 0.30688542),
        RecognizedReceiptLine(text: "TEL", confidence: 0.6188503),
        RecognizedReceiptLine(text: "03-5220-5077", confidence: 0.67130166),
        RecognizedReceiptLine(text: "2022/05/29（日）09:20", confidence: 0.9439335),
        RecognizedReceiptLine(text: "8%", confidence: 0.49864534),
        RecognizedReceiptLine(text: "店lo-0000000009867-0001", confidence: 0.92853785),
        RecognizedReceiptLine(text: "1名", confidence: 0.9898328),
        RecognizedReceiptLine(text: "テイクアウト", confidence: 0.3751142),
        RecognizedReceiptLine(text: "※ホットコーヒー", confidence: 0.44748706),
        RecognizedReceiptLine(text: "外税品計", confidence: 0.9453892),
        RecognizedReceiptLine(text: "超減税率", confidence: 0.085917026),
        RecognizedReceiptLine(text: "合計", confidence: 0.1903395),
        RecognizedReceiptLine(text: "（8%対象", confidence: 0.27822763),
        RecognizedReceiptLine(text: "現金お預り", confidence: 0.15334707),
        RecognizedReceiptLine(text: "お釣り", confidence: 0.16163388),
        RecognizedReceiptLine(text: "1点", confidence: 0.9818705),
        RecognizedReceiptLine(text: "·370", confidence: 0.5593906),
        RecognizedReceiptLine(text: "柽波税率", confidence: 0.7530872),
        RecognizedReceiptLine(text: "会計担当", confidence: 0.30164996),
        RecognizedReceiptLine(text: "001", confidence: 0.61868536),
        RecognizedReceiptLine(text: "No0178502", confidence: 0.43826023),
        RecognizedReceiptLine(text: "※マークは軽減対象商品となります", confidence: 0.3623038),
        RecognizedReceiptLine(text: "·343", confidence: 0.5638771),
        RecognizedReceiptLine(text: "·343", confidence: 0.56476295),
        RecognizedReceiptLine(text: "·27", confidence: 0.5164294),
        RecognizedReceiptLine(text: "·370", confidence: 0.50995445),
        RecognizedReceiptLine(text: "·27)", confidence: 0.3801578),
        RecognizedReceiptLine(text: "·500", confidence: 0.5276003),
        RecognizedReceiptLine(text: "·130", confidence: 0.5625324),
    ]

    #expect(ReceiptOCR.extractKind(from: lines) == .restaurant)
    #expect(ReceiptOCR.extractVendor(from: lines, kind: .restaurant) == "GRANSTA TOKYO")
    #expect(ReceiptOCR.extractDate(from: lines) == "2022-05-29")
    #expect(ReceiptOCR.extractTime(from: lines) == "09:20")
    #expect(totalAmount(from: lines, kind: .restaurant) == Decimal(370))
    #expect(totalCurrency(from: lines, kind: .restaurant) == "JPY")
}

@Test func extractsMonthNameDate() {
    #expect(ReceiptOCR.extractDate(from: "6-19-26") == "2026-06-19")
    #expect(ReceiptOCR.extractDate(from: "6/19/26") == "2026-06-19")
    #expect(ReceiptOCR.extractDate(from: "6/19/2026") == "2026-06-19")
    #expect(ReceiptOCR.extractDate(from: "6/19/2026 8:52 AM") == "2026-06-19")
    #expect(ReceiptOCR.extractDate(from: "6/19/20268:52 AM") == "2026-06-19")
    #expect(ReceiptOCR.extractDate(from: "2022/05/29（日）09:20") == "2022-05-29")
    #expect(ReceiptOCR.extractDate(from: "2022-05-29 09:20") == "2022-05-29")
    #expect(ReceiptOCR.extractDate(from: "Jun 19, 2026") == "2026-06-19")
    #expect(ReceiptOCR.extractDate(from: "June 19 2026") == "2026-06-19")
    #expect(ReceiptOCR.extractDate(from: "Jun. 19, 26") == "2026-06-19")
    #expect(ReceiptOCR.extractDate(from: "June 19, 2026 8:52 AM") == "2026-06-19")
    #expect(ReceiptOCR.extractDate(from: "June 19, 20268:52 AM") == "2026-06-19")
}

@Test func extractsTime() {
    #expect(ReceiptOCR.extractTime(from: "6/19/2026 8:52 AM") == "08:52")
    #expect(ReceiptOCR.extractTime(from: "June 19, 2026 8:52 PM") == "20:52")
    #expect(ReceiptOCR.extractTime(from: "June 19, 20268:52 AM") == "08:52")
    #expect(ReceiptOCR.extractTime(from: "6:23PM") == "18:23")

}

@Test func parsesBrickhouseReceiptLines() {
    let lines = [
        RecognizedReceiptLine(text: "Brickhr", confidence: 0.35398024),
        RecognizedReceiptLine(text: "100 Examp", confidence: 0.53104),
        RecognizedReceiptLine(text: "@bri", confidence: 0.15319291),
        RecognizedReceiptLine(text: "Brickhouse Cafe & Bar", confidence: 0.4850792),
        RecognizedReceiptLine(text: "100 Example St", confidence: 0.4499987),
        RecognizedReceiptLine(text: "Example City,", confidence: 0.7215817),
        RecognizedReceiptLine(text: "CA 00000", confidence: 0.57012314),
        RecognizedReceiptLine(text: "Jun 19, 2026", confidence: 0.6288485),
        RecognizedReceiptLine(text: "6:23PM", confidence: 0.6288485),
        RecognizedReceiptLine(text: "$58.66", confidence: 0.6299266),
        RecognizedReceiptLine(text: "Tip", confidence: 0.31951964),
        RecognizedReceiptLine(text: "Total", confidence: 0.6562717),
        RecognizedReceiptLine(text: "0.", confidence: 0.34403065),
        RecognizedReceiptLine(text: "00", confidence: 0.489579),
        RecognizedReceiptLine(text: "68,66", confidence: 0.64109045),
    ]

    #expect(ReceiptOCR.extractKind(from: lines) == .restaurant)
    #expect(ReceiptOCR.extractVendor(from: lines, kind: .restaurant) == "Brickhouse Cafe & Bar")
    #expect(ReceiptOCR.extractDate(from: lines) == "2026-06-19")
    #expect(ReceiptOCR.extractTime(from: lines) == "18:23")
    #expect(totalAmount(from: lines, kind: .restaurant) == Decimal(string: "68.66"))
}

@Test func parseWaymoReceiptLines() {
    let lines = [
        RecognizedReceiptLine(text: "From: Waymo Receipts noreply@waymo.com", confidence: 1.0),
        RecognizedReceiptLine(text: "Subject: Date: Thanks for riding with Waymo", confidence: 1.0),
        RecognizedReceiptLine(text: "April 15, 2026 at 2:27 PM", confidence: 1.0),
        RecognizedReceiptLine(text: "To: rider@example.invalid", confidence: 1.0),
        RecognizedReceiptLine(text: "200 Example Ave", confidence: 1.0),
        RecognizedReceiptLine(text: "April 15, 2026 at 1:50 PM", confidence: 1.0),
        RecognizedReceiptLine(text: "Subtotal $11.23", confidence: 1.0),
        RecognizedReceiptLine(text: "Mitigation Tax $0.37", confidence: 1.0),
        RecognizedReceiptLine(text: "Trip total $11.60", confidence: 1.0),
        RecognizedReceiptLine(text: "Payment", confidence: 1.0),
        RecognizedReceiptLine(text: "$11.60", confidence: 1.0),
        RecognizedReceiptLine(text: "Nice job! You saved 1566", confidence: 1.0),
        RecognizedReceiptLine(text: "grams of CO2 emissions", confidence: 1.0),
        RecognizedReceiptLine(text: "riding with Waymo's all-", confidence: 1.0),
        RecognizedReceiptLine(text: "electric fleet.*", confidence: 1.0),
        RecognizedReceiptLine(text: "Your trip", confidence: 1.0),
        RecognizedReceiptLine(text: "Distance: 6.5 miles Duration: 33 minutes", confidence: 1.0),
        RecognizedReceiptLine(text: "Pickup Pickup", confidence: 1.0),
        RecognizedReceiptLine(text: "Home", confidence: 1.0),
        RecognizedReceiptLine(text: "200 Example Ave", confidence: 1.0),
        RecognizedReceiptLine(text: "Report lost item", confidence: 1.0),
        RecognizedReceiptLine(text: "Follow along on social", confidence: 1.0),
        RecognizedReceiptLine(text: "Website", confidence: 1.0),
        RecognizedReceiptLine(text: "Blog", confidence: 1.0),
        RecognizedReceiptLine(text: "FAQ", confidence: 1.0),
        RecognizedReceiptLine(
            text: "*CO2 results are calculated based on avoided emissions rate", confidence: 1.0),
        RecognizedReceiptLine(
            text: "of 161 g/passenger mile and assumed occupancy of 1.5", confidence: 1.0),
        RecognizedReceiptLine(text: "passengers. Learn more.", confidence: 1.0),
        RecognizedReceiptLine(
            text: "because you recently took a ride with Waymo.", confidence: 1.0),
        RecognizedReceiptLine(
            text: "All applicable fees/taxes are included in the total amount.", confidence: 1.0),
        RecognizedReceiptLine(text: "Learn more about our trip pricing.", confidence: 1.0),
        RecognizedReceiptLine(text: "Was this email helpful?", confidence: 1.0),
        RecognizedReceiptLine(
            text: "© 2026 Waymo LLC, 100 Example Parkway,", confidence: 1.0),
        RecognizedReceiptLine(text: "Example City, CA 00000", confidence: 1.0),
    ]

    #expect(ReceiptOCR.extractKind(from: lines) == .rideshare)
    #expect(ReceiptOCR.extractVendor(from: lines, kind: .rideshare) == "Waymo")
    #expect(ReceiptOCR.extractDate(from: lines) == "2026-04-15")
    #expect(ReceiptOCR.extractTime(from: lines) == "14:27")
    #expect(totalAmount(from: lines, kind: .rideshare) == Decimal(string: "11.60"))
}

@Test func parsesUberReceiptLines() {
    let lines = [
        RecognizedReceiptLine(text: "From: Uber Receipts <noreply@uber.com>", confidence: 1.0),
        RecognizedReceiptLine(
            text: "Subject: Your Tuesday morning trip with Uber", confidence: 1.0),
        RecognizedReceiptLine(text: "June 23, 2026", confidence: 1.0),
        RecognizedReceiptLine(text: "Trip fare $18.44", confidence: 1.0),
        RecognizedReceiptLine(text: "Booking Fee $2.51", confidence: 1.0),
        RecognizedReceiptLine(text: "Visa •••• 0000 $20.95", confidence: 1.0),
    ]

    #expect(ReceiptOCR.extractKind(from: lines) == .rideshare)
    #expect(ReceiptOCR.extractVendor(from: lines, kind: .rideshare) == "Uber")
    #expect(ReceiptOCR.extractDate(from: lines) == "2026-06-23")
    #expect(totalAmount(from: lines, kind: .rideshare) == Decimal(string: "20.95"))
}

@Test func parsesLyftReceiptLines() {
    let lines = [
        RecognizedReceiptLine(text: "Thanks for riding with Lyft", confidence: 1.0),
        RecognizedReceiptLine(text: "06/24/2026", confidence: 1.0),
        RecognizedReceiptLine(text: "Lyft fare $14.25", confidence: 1.0),
        RecognizedReceiptLine(text: "Tip $3.00", confidence: 1.0),
        RecognizedReceiptLine(text: "Apple Pay $17.25", confidence: 1.0),
    ]

    #expect(ReceiptOCR.extractKind(from: lines) == .rideshare)
    #expect(ReceiptOCR.extractVendor(from: lines, kind: .rideshare) == "Lyft")
    #expect(ReceiptOCR.extractDate(from: lines) == "2026-06-24")
    #expect(totalAmount(from: lines, kind: .rideshare) == Decimal(string: "17.25"))
}

@Test func extractsSupportedRideshareVendors() {
    #expect(
        ReceiptOCR.extractRideshareVendor(from: [
            RecognizedReceiptLine(text: "Uber trip receipt", confidence: 1.0)
        ]) == "Uber")
    #expect(
        ReceiptOCR.extractRideshareVendor(from: [
            RecognizedReceiptLine(text: "Lyft ride receipt", confidence: 1.0)
        ]) == "Lyft")
    #expect(
        ReceiptOCR.extractRideshareVendor(from: [
            RecognizedReceiptLine(text: "Waymo ride receipt", confidence: 1.0)
        ]) == "Waymo")
    #expect(
        ReceiptOCR.extractRideshareVendor(from: [
            RecognizedReceiptLine(text: "Zoox ride receipt", confidence: 1.0)
        ]) == "Zoox")
}

@Test func parsesUnitedAirlineReceiptLines() {
    let lines = [
        RecognizedReceiptLine(text: "From: United Airlines Receipts@united.com", confidence: 1.0),
        RecognizedReceiptLine(
            text: "Subject: Date: eTicket Itinerary and Receipt for Confirmation TEST123",
            confidence: 1.0),
        RecognizedReceiptLine(text: "June 18, 2026 at 3:54 PM", confidence: 1.0),
        RecognizedReceiptLine(text: "Confirmation Number:", confidence: 1.0),
        RecognizedReceiptLine(text: "TEST123", confidence: 1.0),
        RecognizedReceiptLine(
            text: "Flight 1 of 2 UA611 Class: United First (PZ)", confidence: 1.0),
        RecognizedReceiptLine(text: "Purchase Summary", confidence: 1.0),
        RecognizedReceiptLine(text: "Airfare: 509.76 509.76 509.76 509.76", confidence: 1.0),
        RecognizedReceiptLine(text: "U.S. Flight Segment Tax: 10.60 10.60", confidence: 1.0),
        RecognizedReceiptLine(text: "Total Per Passenger: 578.79 USD", confidence: 1.0),
        RecognizedReceiptLine(
            text: "Total: Total: Total: Total: 578.79 USD 578.79 USD",
            confidence: 1.0),
    ]

    #expect(ReceiptOCR.extractKind(from: lines) == .airline)
    #expect(ReceiptOCR.extractVendor(from: lines, kind: .airline) == "United Airlines")
    #expect(ReceiptOCR.extractDate(from: lines) == "2026-06-18")
    #expect(ReceiptOCR.extractTime(from: lines) == "15:54")
    #expect(totalAmount(from: lines, kind: .airline) == Decimal(string: "578.79"))
    #expect(totalCurrency(from: lines, kind: .airline) == "USD")
}

@Test func parsesSouthwestAirlineReceiptLines() {
    let lines = [
        RecognizedReceiptLine(text: "Southwest Airlines", confidence: 1.0),
        RecognizedReceiptLine(text: "AIR Confirmation: ABC123", confidence: 1.0),
        RecognizedReceiptLine(text: "Date: 05/04/2026", confidence: 1.0),
        RecognizedReceiptLine(text: "Base Fare $189.00", confidence: 1.0),
        RecognizedReceiptLine(text: "Taxes and Fees $42.90", confidence: 1.0),
        RecognizedReceiptLine(text: "Total Air Cost $231.90", confidence: 1.0),
    ]

    #expect(ReceiptOCR.extractKind(from: lines) == .airline)
    #expect(ReceiptOCR.extractVendor(from: lines, kind: .airline) == "Southwest Airlines")
    #expect(ReceiptOCR.extractDate(from: lines) == "2026-05-04")
    #expect(totalAmount(from: lines, kind: .airline) == Decimal(string: "231.90"))
}

@Test func airlineTotalIgnoresNonTotalAmounts() {
    let lines = [
        RecognizedReceiptLine(text: "Airfare: 509.76", confidence: 1.0),
        RecognizedReceiptLine(text: "U.S. Transportation Tax: 38.23", confidence: 1.0),
        RecognizedReceiptLine(
            text: "Passenger Civil Aviation Security Service Fee: 11.20", confidence: 1.0),
        RecognizedReceiptLine(text: "Total: 578.79 USD", confidence: 1.0),
    ]

    #expect(airlineTotalAmount(from: lines) == Decimal(string: "578.79"))
}

@Test func parsesEmbassySuitesHotelReceiptLines() {
    let lines = [
        RecognizedReceiptLine(
            text: "Subject: Embassy Suites by Hilton Phoenix Scottsdale Confirmed Booking",
            confidence: 1.0),
        RecognizedReceiptLine(text: "March 19, 2023 at 5:19 PM", confidence: 1.0),
        RecognizedReceiptLine(text: "Embassy Suites by Hilton Phoenix", confidence: 1.0),
        RecognizedReceiptLine(text: "Scottsdale", confidence: 1.0),
        RecognizedReceiptLine(text: "Subtotal: $371.15", confidence: 1.0),
        RecognizedReceiptLine(text: "Taxes & Fees: $111.40", confidence: 1.0),
        RecognizedReceiptLine(text: "Service Charge: $15.99", confidence: 1.0),
        RecognizedReceiptLine(text: "Total Cost: $498.54", confidence: 1.0),
    ]

    #expect(ReceiptOCR.extractKind(from: lines) == .hotel)
    #expect(ReceiptOCR.extractVendor(from: lines, kind: .hotel) == "Embassy Suites")
    #expect(ReceiptOCR.extractDate(from: lines) == "2023-03-19")
    #expect(ReceiptOCR.extractTime(from: lines) == "17:19")
    #expect(totalAmount(from: lines, kind: .hotel) == Decimal(string: "498.54"))
}

@Test func hotelTotalIgnoresSubtotalWhenExplicitTotalExists() {
    let lines = [
        RecognizedReceiptLine(text: "Subtotal: $371.15", confidence: 1.0),
        RecognizedReceiptLine(text: "Taxes & Fees: $111.40", confidence: 1.0),
        RecognizedReceiptLine(text: "Service Charge: $15.99", confidence: 1.0),
        RecognizedReceiptLine(text: "Total Cost: $498.54", confidence: 1.0),
    ]

    #expect(hotelTotalAmount(from: lines) == Decimal(string: "498.54"))
}

@Test func parsesHiltonFolioHotelReceiptLines() {
    let lines = [
        RecognizedReceiptLine(
            text: "From: Hilton Grand Vacations hgv@transactions.hiltongrandvacations.com",
            confidence: 1.0),
        RecognizedReceiptLine(text: "Subject: Guest Folio", confidence: 1.0),
        RecognizedReceiptLine(text: "Date: June 18, 2026 at 8:56 PM", confidence: 1.0),
        RecognizedReceiptLine(text: "Resort: ELARA, A HILTON CLUB", confidence: 1.0),
        RecognizedReceiptLine(
            text: "Date Doc # Description Source Bill To Credit Charge", confidence: 1.0),
        RecognizedReceiptLine(
            text: "06/17/2026 DEPTRN ADV DEP TRANSFR XFR2FOLIO 00/00000 522.02",
            confidence: 1.0),
        RecognizedReceiptLine(
            text: "06/17/2026 NGTAUD RESORT CHARGE ELARA BHC 00/00000 40.00",
            confidence: 1.0),
        RecognizedReceiptLine(
            text: "06/17/2026 NGTAUD ROOM TAX ROOM TAX 00/00000 5.35",
            confidence: 1.0),
        RecognizedReceiptLine(
            text: "06/17/2026 NGTAUD HGVC RENTAL ELARA BHC 00/00000 420.42",
            confidence: 1.0),
        RecognizedReceiptLine(
            text: "06/17/2026 NGTAUD ROOM TAX ROOM TAX 00/00000 56.25",
            confidence: 1.0),
        RecognizedReceiptLine(text: "TAX INCLUDED FOLIO BALANCE 0.00", confidence: 1.0),
    ]

    #expect(ReceiptOCR.extractKind(from: lines) == .hotel)
    #expect(ReceiptOCR.extractVendor(from: lines, kind: .hotel) == "Hilton")
    #expect(ReceiptOCR.extractDate(from: lines) == "2026-06-18")
    #expect(ReceiptOCR.extractTime(from: lines) == "20:56")
    #expect(totalAmount(from: lines, kind: .hotel) == Decimal(string: "522.02"))
}

@Test func extractsSupportedHotelVendors() {
    #expect(
        ReceiptOCR.extractHotelVendor(from: [
            RecognizedReceiptLine(text: "Expedia booking receipt", confidence: 1.0)
        ]) == "Expedia")
    #expect(
        ReceiptOCR.extractHotelVendor(from: [
            RecognizedReceiptLine(text: "Embassy Suites by Hilton Phoenix", confidence: 1.0)
        ]) == "Embassy Suites")
    #expect(
        ReceiptOCR.extractHotelVendor(from: [
            RecognizedReceiptLine(text: "Farmers Daughter Hotel", confidence: 1.0)
        ]) == "Farmers Daughter")
    #expect(
        ReceiptOCR.extractHotelVendor(from: [
            RecognizedReceiptLine(text: "Hilton Grand Vacations", confidence: 1.0)
        ]) == "Hilton")
}

@Test func unknownReceiptDoesNotExtractVendorOrTotal() {
    let lines = [
        RecognizedReceiptLine(text: "Receipt", confidence: 1.0),
        RecognizedReceiptLine(text: "June 18, 2026", confidence: 1.0),
        RecognizedReceiptLine(text: "Amount $42.00", confidence: 1.0),
    ]

    let kind = ReceiptOCR.extractKind(from: lines)

    #expect(kind == .unknown)
    #expect(ReceiptOCR.extractVendor(from: lines, kind: kind) == nil)
    #expect(ReceiptOCR.extractTotal(from: lines, kind: kind) == nil)
}
