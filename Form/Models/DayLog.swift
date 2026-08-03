import Foundation
import SwiftData

@Model
final class DayLog {
    var date: Date
    var activeCaloriesBurnt: Double

    init(date: Date = Date(), activeCaloriesBurnt: Double = 0) {
        self.date = Calendar.current.startOfDay(for: date)
        self.activeCaloriesBurnt = activeCaloriesBurnt
    }
}
