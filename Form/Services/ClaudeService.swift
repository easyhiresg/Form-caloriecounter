import Foundation
import UIKit

struct ClaudeService {

    enum ClaudeError: LocalizedError {
        case missingAPIKey
        case invalidResponse
        case apiError(String)

        var errorDescription: String? {
            switch self {
            case .missingAPIKey:
                return "Claude API key is missing. Add it in Profile settings."
            case .invalidResponse:
                return "Could not parse a calorie estimate from the response."
            case .apiError(let msg):
                return msg
            }
        }
    }

    static func estimateCalories(image: UIImage?, description: String, apiKey: String) async throws -> Double {
        guard !apiKey.isEmpty else { throw ClaudeError.missingAPIKey }

        let url = URL(string: "https://api.anthropic.com/v1/messages")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        var contentBlocks: [[String: Any]] = []

        if let image = image, let jpegData = image.jpegData(compressionQuality: 0.7) {
            contentBlocks.append([
                "type": "image",
                "source": [
                    "type": "base64",
                    "media_type": "image/jpeg",
                    "data": jpegData.base64EncodedString()
                ]
            ])
        }

        let prompt: String
        if description.isEmpty {
            prompt = "Estimate the total calories in this meal photo. Respond with ONLY a single integer number representing total calories, nothing else."
        } else {
            prompt = "Meal: \(description). Estimate the total calories for this meal. Respond with ONLY a single integer number representing total calories, nothing else."
        }
        contentBlocks.append(["type": "text", "text": prompt])

        let body: [String: Any] = [
            "model": "claude-haiku-4-5-20251001",
            "max_tokens": 64,
            "messages": [["role": "user", "content": contentBlocks]]
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        if let http = response as? HTTPURLResponse, http.statusCode != 200 {
            let msg = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw ClaudeError.apiError("API error \(http.statusCode): \(msg)")
        }

        guard
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let content = (json["content"] as? [[String: Any]])?.first,
            let text = content["text"] as? String
        else { throw ClaudeError.invalidResponse }

        // Extract first integer from the response text
        if let range = text.range(of: #"\d+"#, options: .regularExpression),
           let calories = Double(text[range]) {
            return calories
        }
        throw ClaudeError.invalidResponse
    }
}
