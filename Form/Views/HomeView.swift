import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @Query(sort: \Meal.date, order: .reverse) private var allMeals: [Meal]
    @Query(sort: \DayLog.date, order: .reverse) private var allDayLogs: [DayLog]

    @State private var showingAddMeal = false
    @State private var showCalorieBreakdown = false

    private var profile: UserProfile? { profiles.first }

    private var todayMeals: [Meal] {
        let today = Calendar.current.startOfDay(for: Date())
        return allMeals.filter { Calendar.current.startOfDay(for: $0.date) == today }
    }

    private var todayLog: DayLog? {
        let today = Calendar.current.startOfDay(for: Date())
        return allDayLogs.first { $0.date == today }
    }

    private var totalCaloriesEaten: Double {
        todayMeals.reduce(0) { $0 + $1.estimatedCalories }
    }

    private var activeCalories: Double {
        todayLog?.activeCaloriesBurnt ?? 0
    }

    private var netCalories: Double {
        totalCaloriesEaten - activeCalories
    }

    private var calorieTarget: Double {
        profile?.dailyCalorieTarget ?? 2000
    }

    private var deficit: Double {
        calorieTarget - netCalories
    }

    private var isDeficit: Bool { deficit >= 0 }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    summaryCard
                    activeCaloriesCard
                    if showCalorieBreakdown, let profile = profile {
                        breakdownCard(profile: profile)
                    }
                    mealsSection
                }
                .padding()
            }
            .navigationTitle(greetingTitle)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddMeal = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showingAddMeal) {
                AddMealView()
            }
        }
    }

    // MARK: - Summary Card

    private var summaryCard: some View {
        VStack(spacing: 16) {
            // Calorie ring
            ZStack {
                Circle()
                    .stroke(Color(.systemFill), lineWidth: 18)
                    .frame(width: 160, height: 160)

                Circle()
                    .trim(from: 0, to: min(netCalories / max(calorieTarget, 1), 1.2))
                    .stroke(
                        netCalories > calorieTarget
                            ? (profile?.showSurplusWarning == true ? Color.red : Color.orange)
                            : Color.green,
                        style: StrokeStyle(lineWidth: 18, lineCap: .round)
                    )
                    .frame(width: 160, height: 160)
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(duration: 0.6), value: netCalories)

                VStack(spacing: 2) {
                    Text("\(Int(netCalories))")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                    Text("of \(Int(calorieTarget))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("kcal")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            // Stats row
            HStack(spacing: 0) {
                statCell(label: "Eaten", value: "\(Int(totalCaloriesEaten))", unit: "kcal", color: .blue)
                Divider().frame(height: 40)
                statCell(label: "Active", value: "-\(Int(activeCalories))", unit: "kcal", color: .orange)
                Divider().frame(height: 40)
                statCell(
                    label: isDeficit ? "Deficit" : "Surplus",
                    value: "\(Int(abs(deficit)))",
                    unit: "kcal",
                    color: isDeficit ? .green : .red
                )
            }

            // Breakdown toggle
            Toggle("Show calorie breakdown", isOn: $showCalorieBreakdown)
                .font(.caption)
                .foregroundStyle(.secondary)
                .toggleStyle(.switch)
                .controlSize(.mini)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func statCell(label: String, value: String, unit: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.headline.bold())
                .foregroundStyle(color)
            Text(unit)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Active Calories Card

    private var activeCaloriesCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Active Calories Burnt", systemImage: "flame.fill")
                .font(.headline)
                .foregroundStyle(.orange)

            HStack(spacing: 12) {
                Slider(
                    value: Binding(
                        get: { activeCalories },
                        set: { updateActiveCalories($0) }
                    ),
                    in: 0...2000,
                    step: 10
                )
                .tint(.orange)

                Text("\(Int(activeCalories))")
                    .font(.subheadline.monospacedDigit().bold())
                    .frame(width: 44)
            }

            Stepper(
                "Fine-tune: \(Int(activeCalories)) kcal",
                value: Binding(
                    get: { activeCalories },
                    set: { updateActiveCalories($0) }
                ),
                in: 0...5000,
                step: 25
            )
            .font(.subheadline)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Breakdown Card

    private func breakdownCard(profile: UserProfile) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Calorie Breakdown", systemImage: "chart.bar.fill")
                .font(.headline)

            Divider()

            rowItem("BMR", value: "\(Int(profile.bmr)) kcal/day")
            rowItem("TDEE", value: "\(Int(profile.tdee)) kcal/day")
            rowItem("Daily Target", value: "\(Int(profile.dailyCalorieTarget)) kcal/day", bold: true)
            rowItem("Goal", value: profile.targetWeightKg < profile.currentWeightKg ? "Lose weight" : "Gain weight")
            rowItem("Duration", value: "\(profile.targetDurationDays) days")
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func rowItem(_ label: String, value: String, bold: Bool = false) -> some View {
        HStack {
            Text(label)
                .font(bold ? .subheadline.bold() : .subheadline)
            Spacer()
            Text(value)
                .font(.subheadline)
                .foregroundStyle(bold ? .primary : .secondary)
        }
    }

    // MARK: - Meals Section

    private var mealsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today's Meals")
                    .font(.headline)
                Spacer()
                Text(Date().formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if todayMeals.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "fork.knife.circle")
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)
                    Text("No meals logged yet")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Button("Add your first meal") {
                        showingAddMeal = true
                    }
                    .font(.subheadline)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
            } else {
                ForEach(MealType.allCases, id: \.self) { type in
                    let meals = todayMeals.filter { $0.mealType == type }
                    if !meals.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Label(type.rawValue, systemImage: type.icon)
                                .font(.subheadline.bold())
                                .foregroundStyle(.secondary)
                                .padding(.top, 4)

                            ForEach(meals) { meal in
                                MealRowView(meal: meal)
                                if meal.id != meals.last?.id {
                                    Divider()
                                }
                            }
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Helpers

    private var greetingTitle: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        default: return "Good Evening"
        }
    }

    private func updateActiveCalories(_ value: Double) {
        let today = Calendar.current.startOfDay(for: Date())
        if let log = todayLog {
            log.activeCaloriesBurnt = value
        } else {
            let newLog = DayLog(date: today, activeCaloriesBurnt: value)
            modelContext.insert(newLog)
        }
    }
}
