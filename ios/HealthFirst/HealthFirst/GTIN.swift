import Foundation

enum GTIN {
    /// Strips non-digits for manual entry and scan pipelines.
    static func normalizedDigits(_ raw: String) -> String {
        raw.filter(\.isNumber)
    }

    /// MVP validation: accept common GTIN/UPC lengths after normalization.
    static func isPlausible(_ digits: String) -> Bool {
        let count = digits.count
        return (8 ... 14).contains(count)
    }
}
