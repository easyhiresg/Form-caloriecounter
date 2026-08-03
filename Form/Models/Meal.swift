import Foundation
import SwiftData

enum MealType: String, CaseIterable, Codable {
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"
    case snack = "Snack"

    var icon: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.fill"
        case .snack: return "leaf.fill"
        }
    }
}

@Model
final class Meal {
    var date: Date
    var mealTypeRaw: String
    var photoData: Data?
    var mealDescription: String
    var estimatedCalories: Double
    var isAnalysed: Bool

    var mealType: MealType {
        get { MealType(rawValue: mealTypeRaw) ?? .snack }
        set { mealTypeRaw = newValue.rawValue }
    }

    var dayDate: Date {
        Calendar.current.startOfDay(for: date)
    }

    init(
        date: Date = Date(),
        mealType: MealType = .lunch,
        photoData: Data? = nil,
        mealDescription: String = "",
        estimatedCalories: Double = 0,
        isAnalysed: Bool = false
    ) {
        self.date = date
        self.mealTypeRaw = mealType.rawValue
        self.photoData = photoData
        self.mealDescription = mealDescription
        self.estimatedCalories = estimatedCalories
        self.isAnalysed = isAnalysed
    }
}
