import SwiftUI
import SwiftData

struct HistoryView: View {
    @Query(sort: \Meal.date, order: .reverse) private var allMeals: [Meal]
    @Query(sort: \DayLog.date, order: .reverse) private var allDayLogs: [DayLog]
    @Query private var profiles: [UserProfile]

    private var profile: UserProfile? { profiles.first }

    private var groupedMeals: [Date: [Meal]] {
        Dictionary(grouping: allMeals) {
            Calendar.current.startOfDay(for: $0.date)
        }
    }

    private var sortedDates: [Date] {
        groupedMeals.keys.sorted(by: >)
    }

    var body: some View {
        NavigationStack {
            List {
                if sortedDates.isEmpty {
                    ContentUnavailableView(
                        "No History Yet",
                        systemImage: "calendar.badge.clock",
                        description: Text("Start logging meals to build your history.")
                    )
                } else {
                    ForEach(sortedDates, id: \.self) { date in
                        let meals = groupedMeals[date] ?? []
                        let log = allDayLogs.first { $0.date == date }

                        NavigationLink {
                            DayDetailView(date: date, meals: meals, dayLog: log, profile: profile)
                        } label: {
                            DayRowView(date: date, meals: meals, dayLog: log, profile: profile)
                        }
                    }
                }
            }
            .navigationTitle("History")
        }
    }
}

struct DayRowView: View {
    let date: Date
    let meals: [Meal]
    let dayLog: DayLog?
    let profile: UserProfile?

    private var totalCalories: Double { meals.reduce(0) { $0 + $1.estimatedCalories } }
    private var activeCalories: Double { dayLog?.activeCaloriesBurnt ?? 0 }
    private var netCalories: Double { totalCalories - activeCalories }
    private var target: Double { profile?.dailyCalorieTarget ?? 2000 }
    private var deficit: Double { target - netCalories }
    private var isDeficit: Bool { deficit >= 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(date.formatted(date: .abbreviated, time: .omitted))
                    .font(.headline)
                Spacer()
                Text(isDeficit ? "-\(Int(deficit)) deficit" : "+\(Int(abs(deficit))) surplus")
                    .font(.caption.bold())
                    .foregroundStyle(isDeficit ? .green : .red)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background((isDeficit ? Color.green : Color.red).opacity(0.12))
                    .clipShape(Capsule())
            }

            HStack(spacing: 14) {
                Label("\(meals.count) meals", systemImage: "fork.knife")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Label("\(Int(totalCalories)) eaten", systemImage: "flame")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if activeCalories > 0 {
                    Label("\(Int(activeCalories)) active", systemImage: "figure.run")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct DayDetailView: View {
    let date: Date
    let meals: [Meal]
    let dayLog: DayLog?
    let profile: UserProfile?

    private var totalCalories: Double { meals.reduce(0) { $0 + $1.estimatedCalories } }
    private var activeCalories: Double { dayLog?.activeCaloriesBurnt ?? 0 }
    private var netCalories: Double { totalCalories - activeCalories }
    private var target: Double { profile?.dailyCalorieTarget ?? 2000 }
    private var deficit: Double { target - netCalories }
    private var isDeficit: Bool { deficit >= 0 }

    var body: some View {
        List {
            Section("Summary") {
                summaryRow("Calorie Target", value: "\(Int(target)) kcal", color: .primary)
                summaryRow("Eaten", value: "\(Int(totalCalories)) kcal", color: .blue)
                summaryRow("Active Burnt", value: "-\(Int(activeCalories)) kcal", color: .orange)
                summaryRow("Net", value: "\(Int(netCalories)) kcal", color: .primary)
                summaryRow(
                    isDeficit ? "Deficit" : "Surplus",
                    value: "\(Int(abs(deficit))) kcal",
                    color: isDeficit ? .green : .red,
                    bold: true
                )
            }

            ForEach(MealType.allCases, id: \.self) { type in
                let typeMeals = meals.filter { $0.mealType == type }
                if !typeMeals.isEmpty {
                    Section {
                        ForEach(typeMeals) { meal in MealRowView(meal: meal) }
                    } header: {
                        Label(type.rawValue, systemImage: type.icon)
                    }
                }
            }
        }
        .navigationTitle(date.formatted(date: .abbreviated, time: .omitted))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func summaryRow(_ label: String, value: String, color: Color, bold: Bool = false) -> some View {
        HStack {
            Text(label).font(bold ? .body.bold() : .body)
            Spacer()
            Text(value)
                .foregroundStyle(color)
                .font(bold ? .body.bold() : .body)
        }
    }
}
