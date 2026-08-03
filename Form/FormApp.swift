import SwiftUI
import SwiftData

@main
struct FormApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [UserProfile.self, Meal.self, DayLog.self])
    }
}
