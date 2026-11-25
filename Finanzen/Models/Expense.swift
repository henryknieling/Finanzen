import Foundation

struct Expense: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var amount: Double
    var category: String
    var note: String
    var date: Date
}

enum ExpenseCategory {
    static func icon(for category: String) -> String {
        switch category {
        case "Lebensmittel": "basket"
        case "Transport": "tram"
        case "Wohnen": "house"
        case "Freizeit": "sparkles"
        case "Gesundheit": "cross.case"
        default: "eurosign.circle"
        }
    }

    static func localizedName(for category: String) -> String {
        switch category {
        case "Lebensmittel": String(localized: "Lebensmittel")
        case "Transport": String(localized: "Transport")
        case "Wohnen": String(localized: "Wohnen")
        case "Freizeit": String(localized: "Freizeit")
        case "Gesundheit": String(localized: "Gesundheit")
        default: String(localized: "Sonstiges")
        }
    }
}
