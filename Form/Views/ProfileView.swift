import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]

    var body: some View {
        NavigationStack {
            if let profile = profiles.first {
                ProfileFormView(profile: profile)
            } else {
                ContentUnavailableView("No Profile", systemImage: "person.badge.plus")
            }
        }
    }
}

struct ProfileFormView: View {
    @Bindable var profile: UserProfile

    var body: some View {
        Form {
            personalSection
            weightGoalsSection
            activitySection
            targetsSection
            preferencesSection
            apiKeySection
        }
        .navigationTitle("Profile")
    }

    // MARK: - Sections

    private var personalSection: some View {
        Section("Personal Info") {
            TextField("Your Name", text: $profile.name)

            HStack {
                Text("Age")
                Spacer()
                Stepper("\(profile.age) yrs", value: $profile.age, in: 10...100)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Height")
                    Spacer()
                    Text("\(Int(profile.heightCm)) cm")
                        .foregroundStyle(.secondary)
                }
                Slider(value: $profile.heightCm, in: 100...250, step: 1)
            }

            Picker("Gender", selection: $profile.genderRaw) {
                ForEach(Gender.allCases, id: \.rawValue) { g in
                    Text(g.rawValue).tag(g.rawValue)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private var weightGoalsSection: some View {
        Section("Weight Goals") {
            weightSlider(
                label: "Current Weight",
                value: $profile.currentWeightKg,
                range: 30...250
            )
            weightSlider(
                label: "Target Weight",
                value: $profile.targetWeightKg,
                range: 30...250
            )

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Duration")
                    Spacer()
                    Text("\(profile.targetDurationDays) days")
                        .foregroundStyle(.secondary)
                }
                Slider(
                    value: Binding(
                        get: { Double(profile.targetDurationDays) },
                        set: { profile.targetDurationDays = Int($0) }
                    ),
                    in: 7...365,
                    step: 7
                )
            }
        }
    }

    private func weightSlider(label: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                Spacer()
                Text(String(format: "%.1f kg", value.wrappedValue))
                    .foregroundStyle(.secondary)
            }
            Slider(value: value, in: range, step: 0.5)
        }
    }

    private var activitySection: some View {
        Section("Activity Level") {
            Picker("Activity", selection: $profile.activityLevelRaw) {
                ForEach(ActivityLevel.allCases, id: \.rawValue) { level in
                    Text(level.rawValue).tag(level.rawValue)
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()
        }
    }

    private var targetsSection: some View {
        Section("Calculated Targets") {
            targetRow("BMR", value: "\(Int(profile.bmr)) kcal/day")
            targetRow("TDEE", value: "\(Int(profile.tdee)) kcal/day")
            HStack {
                Text("Daily Target")
                    .bold()
                Spacer()
                Text("\(Int(profile.dailyCalorieTarget)) kcal/day")
                    .foregroundStyle(.blue)
                    .bold()
            }
        }
    }

    private func targetRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text(value).foregroundStyle(.secondary)
        }
    }

    private var preferencesSection: some View {
        Section("Preferences") {
            Toggle("Auto-estimate when photo selected", isOn: $profile.autoEstimate)
            Toggle("Warn when calorie surplus", isOn: $profile.showSurplusWarning)
        }
    }

    private var apiKeySection: some View {
        Section {
            SecureField("Paste your API key here", text: $profile.claudeAPIKey)
                .textContentType(.password)
        } header: {
            Text("Claude API Key")
        } footer: {
            Text("Required for AI calorie estimation. Get yours at console.anthropic.com")
        }
    }
}
