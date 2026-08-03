import SwiftUI
import SwiftData
import PhotosUI

struct AddMealView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var profiles: [UserProfile]

    @State private var selectedMealType: MealType = .lunch
    @State private var description: String = ""
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var estimatedCalories: Double = 0
    @State private var isEstimating = false
    @State private var errorMessage: String?
    @State private var showCamera = false
    @State private var hasEstimated = false

    private var profile: UserProfile? { profiles.first }
    private var canEstimate: Bool { selectedImage != nil || !description.isEmpty }

    var body: some View {
        NavigationStack {
            Form {
                mealTypeSection
                photoSection
                descriptionSection
                calorieSection
            }
            .navigationTitle("Add Meal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveMeal() }
                        .disabled(estimatedCalories <= 0)
                }
            }
            .sheet(isPresented: $showCamera) {
                CameraView(image: $selectedImage, isPresented: $showCamera)
                    .ignoresSafeArea()
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        selectedImage = image
                        if profile?.autoEstimate == true {
                            estimateCalories()
                        }
                    }
                }
            }
        }
    }

    // MARK: - Sections

    private var mealTypeSection: some View {
        Section("Meal Type") {
            Picker("Type", selection: $selectedMealType) {
                ForEach(MealType.allCases, id: \.self) { type in
                    Label(type.rawValue, systemImage: type.icon).tag(type)
                }
            }
            .pickerStyle(.menu)
        }
    }

    private var photoSection: some View {
        Section("Photo") {
            if let image = selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .listRowInsets(EdgeInsets())

                Button(role: .destructive) {
                    selectedImage = nil
                    selectedPhotoItem = nil
                } label: {
                    Label("Remove Photo", systemImage: "trash")
                }
            }

            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                Label("Choose from Library", systemImage: "photo.on.rectangle")
            }

            Button {
                showCamera = true
            } label: {
                Label("Take Photo", systemImage: "camera")
            }
        }
    }

    private var descriptionSection: some View {
        Section("Ingredients & Quantities") {
            TextField(
                "e.g. 200g grilled chicken, 1 cup rice, mixed veggies",
                text: $description,
                axis: .vertical
            )
            .lineLimit(3...6)
        }
    }

    private var calorieSection: some View {
        Section {
            // AI estimate button
            Button {
                estimateCalories()
            } label: {
                HStack {
                    if isEstimating {
                        ProgressView().controlSize(.small)
                        Text("Estimating…")
                    } else {
                        Image(systemName: "sparkles")
                        Text(hasEstimated ? "Re-estimate with AI" : "Estimate with AI")
                    }
                }
            }
            .disabled(isEstimating || !canEstimate)

            if let error = errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            // Manual slider — always visible
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(hasEstimated ? "Adjust calories" : "Or set manually")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(Int(estimatedCalories)) kcal")
                        .font(.subheadline.bold())
                }
                Slider(value: $estimatedCalories, in: 0...3000, step: 10)
            }
        } header: {
            Text("Calories")
        } footer: {
            if !canEstimate {
                Text("Add a photo or description to enable AI estimation.")
            }
        }
    }

    // MARK: - Actions

    private func estimateCalories() {
        guard let apiKey = profile?.claudeAPIKey, !apiKey.isEmpty else {
            errorMessage = "Add your Claude API key in Profile settings first."
            return
        }
        isEstimating = true
        errorMessage = nil

        Task {
            do {
                let calories = try await ClaudeService.estimateCalories(
                    image: selectedImage,
                    description: description,
                    apiKey: apiKey
                )
                await MainActor.run {
                    estimatedCalories = calories
                    hasEstimated = true
                    isEstimating = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    isEstimating = false
                }
            }
        }
    }

    private func saveMeal() {
        let meal = Meal(
            date: Date(),
            mealType: selectedMealType,
            photoData: selectedImage?.jpegData(compressionQuality: 0.7),
            mealDescription: description,
            estimatedCalories: estimatedCalories,
            isAnalysed: hasEstimated
        )
        modelContext.insert(meal)
        dismiss()
    }
}
