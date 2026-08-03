import SwiftUI

struct MealRowView: View {
    let meal: Meal

    var body: some View {
        HStack(spacing: 12) {
            if let data = meal.photoData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 52, height: 52)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.tertiarySystemFill))
                    .frame(width: 52, height: 52)
                    .overlay {
                        Image(systemName: "fork.knife")
                            .foregroundStyle(.secondary)
                    }
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(meal.mealDescription.isEmpty ? meal.mealType.rawValue : meal.mealDescription)
                    .font(.subheadline)
                    .lineLimit(2)

                if meal.isAnalysed {
                    Label("AI estimated", systemImage: "sparkles")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Text("\(Int(meal.estimatedCalories)) kcal")
                .font(.subheadline.bold())
        }
        .padding(.vertical, 2)
    }
}
