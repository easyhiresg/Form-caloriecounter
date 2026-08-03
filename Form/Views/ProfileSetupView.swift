import SwiftUI
import SwiftData

struct ProfileSetupView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var name: String = ""
    @State private var age: Int = 25
    @State private var heightCm: Double = 170
    @State private var gender: Gender = .male
    @State private var currentWeightKg: Double = 70
    @State private var targetWeightKg: Double = 65
    @State private var targetDurationDays: Int = 90
    @State private var activityLevel: ActivityLevel = .moderatelyActive
    @State private var claudeAPIKey: String = ""

    var body: some View {
        NavigationStack {
            Form {
                welcomeSection
                personalSection
                weightGoalsSection
                activitySection
                apiKeySection
                saveSection
            }
            .navigationTitle("Set Up Profile")
        }
    }

    // MARK: - Sections

    private var welcomeSection: some View {
        Section {
            VStack(spacing: 10) {
                Image(systemName: "flame.circle.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(.orange)
                Text("Welcome to CalTrack")
                    .font(.title2.bold())
                Text("Set up your profile to get personalised calorie targets based on your body and goals.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
        .listRowBackground(Color.clear)
    }

    private var personalSection: some View {
        Section("Personal Info") {
            TextField("Your Name (optional)", text: $name)

            HStack {
                Text("Age")
                Spacer()
                Stepper("\(age) years", value: $age, in: 10...100)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Height")
                    Spacer()
                    Text("\(Int(heightCm)) cm")
                        .foregroundStyle(.secondary)
                }
                Slider(value: $heightCm, in: 100...250, step: 1)
            }

            Picker("Gender", selection: $gender) {
                ForEach(Gender.allCases, id: \.self) { g in
                    Text(g.rawValue).tag(g)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private var weightGoalsSection: some View {
        Section("Weight Goals") {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Current Weight")
                    Spacer()
                    Text(String(format: "%.1f kg", currentWeightKg))
                        .foregroundStyle(.secondary)
                }
                Slider(value: $currentWeightKg, in: 30...250, step: 0.5)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Target Weight")
                    Spacer()
                    Text(String(format: "%.1f kg", targetWeightKg))
                        .foregroundStyle(.secondary)
                }
                Slider(value: $targetWeightKg, in: 30...250, step: 0.5)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Duration")
                    Spacer()
                    Text("\(targetDurationDays) days")
                        .foregroundStyle(.secondary)
                }
                Slider(
                    value: Binding(
                        get: { Double(targetDurationDays) },
                        set: { targetDurationDays = Int($0) }
                    ),
                    in: 7...365,
                    step: 7
                )
            }
        }
    }

    private var activitySection: some View {
        Section("Activity Level") {
            Picker("Activity", selection: $activityLevel) {
                ForEach(ActivityLevel.allCases, id: \.self) { level in
                    Text(level.rawValue).tag(level)
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()
        }
    }

    private var apiKeySection: some View {
        Section {
            SecureField("Claude API Key (optional)", text: $claudeAPIKey)
                .textContentType(.password)
        } header: {
            Text("Claude API Key")
        } footer: {
            Text("Required for AI calorie estimation. You can add this later in Profile settings.")
        }
    }

    private var saveSection: some View {
        Section {
            Button {
                saveProfile()
            } label: {
                Text("Get Started")
                    .frame(maxWidth: .infinity, alignment: .center)
                    .bold()
            }
        }
    }

    // MARK: - Action

    private func saveProfile() {
        let profile = UserProfile(
            name: name,
            age: age,
            heightCm: heightCm,
            gender: gender,
            currentWeightKg: currentWeightKg,
            targetWeightKg: targetWeightKg,
            targetDurationDays: targetDurationDays,
            activityLevel: activityLevel,
            claudeAPIKey: claudeAPIKey
        )
        modelContext.insert(profile)
    }
}
