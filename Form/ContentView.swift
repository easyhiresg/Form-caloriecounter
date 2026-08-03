import SwiftUI
import SwiftData

struct ContentView: View {
    @Query private var profiles: [UserProfile]

    var body: some View {
        if profiles.isEmpty {
            ProfileSetupView()
        } else {
            TabView {
                HomeView()
                    .tabItem { Label("Today", systemImage: "flame.fill") }

                HistoryView()
                    .tabItem { Label("History", systemImage: "calendar") }

                ProfileView()
                    .tabItem { Label("Profile", systemImage: "person.fill") }
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [UserProfile.self, Meal.self, DayLog.self], inMemory: true)
}
