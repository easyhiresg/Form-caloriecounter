import Foundation
import SwiftData

enum ActivityLevel: String, CaseIterable, Codable {
    case sedentary = "Sedentary"
    case lightlyActive = "Lightly Active"
    case moderatelyActive = "Moderately Active"
    case veryActive = "Very Active"
    case extraActive = "Extra Active"

    var multiplier: Double {
        switch self {
        case .sedentary: return 1.2
        case .lightlyActive: return 1.375
        case .moderatelyActive: return 1.55
        case .veryActive: return 1.725
        case .extraActive: return 1.9
        }
    }
}

enum Gender: String, CaseIterable, Codable {
    case male = "Male"
    case female = "Female"
}

@Model
final class UserProfile {
    var name: String
    var age: Int
    var heightCm: Double
    var genderRaw: String
    var currentWeightKg: Double
    var targetWeightKg: Double
    var targetDurationDays: Int
    var activityLevelRaw: String
    var claudeAPIKey: String
    var autoEstimate: Bool
    var showSurplusWarning: Bool

    var gender: Gender {
        get { Gender(rawValue: genderRaw) ?? .male }
        set { genderRaw = newValue.rawValue }
    }

    var activityLevel: ActivityLevel {
        get { ActivityLevel(rawValue: activityLevelRaw) ?? .moderatelyActive }
        set { activityLevelRaw = newValue.rawValue }
    }

    // Mifflin-St Jeor BMR formula
    var bmr: Double {
        let base = 10 * currentWeightKg + 6.25 * heightCm - 5 * Double(age)
        return gender == .male ? base + 5 : base - 161
    }

    var tdee: Double {
        bmr * activityLevel.multiplier
    }

    // Daily calorie target adjusted for weight loss/gain goal
    var dailyCalorieTarget: Double {
        let weightDiffKg = currentWeightKg - targetWeightKg
        let dailyAdjustment = (weightDiffKg * 7700) / Double(max(targetDurationDays, 1))
        return max(tdee - dailyAdjustment, 1200)
    }

    init(
        name: String = "",
        age: Int = 25,
        heightCm: Double = 170,
        gender: Gender = .male,
        currentWeightKg: Double = 70,
        targetWeightKg: Double = 65,
        targetDurationDays: Int = 90,
        activityLevel: ActivityLevel = .moderatelyActive,
        claudeAPIKey: String = "",
        autoEstimate: Bool = false,
        showSurplusWarning: Bool = true
    ) {
        self.name = name
        self.age = age
        self.heightCm = heightCm
        self.genderRaw = gender.rawValue
        self.currentWeightKg = currentWeightKg
        self.targetWeightKg = targetWeightKg
        self.targetDurationDays = targetDurationDays
        self.activityLevelRaw = activityLevel.rawValue
        self.claudeAPIKey = claudeAPIKey
        self.autoEstimate = autoEstimate
        self.showSurplusWarning = showSurplusWarning
    }
}
