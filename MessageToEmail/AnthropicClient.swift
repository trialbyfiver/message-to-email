import Foundation

struct GeneratedEmail {
    let subject: String
    let body: String
}

struct AnthropicClient {
    private let apiKey: String
    private let model = "claude-opus-4-6"
    private let baseURL = URL(string: "https://api.anthropic.com/v1/messages")!

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    func generateEmail(from messagesText: String, contact: String) async throws -> GeneratedEmail {
        let prompt = """
        I have the following text message conversation with \(contact):

        ---
        \(messagesText)
        ---

        Please compose a professional email that:
        1. Captures the key topics, decisions, and action items from this conversation
        2. Has a clear, concise subject line
        3. Is well-structured with a greeting, organized body paragraphs, and a sign-off
        4. Maintains a professional but warm tone appropriate to the relationship

        Return ONLY a JSON object with this exact structure, no other text:
        {"subject": "...", "body": "..."}
        """

        let requestBody: [String: Any] = [
            "model": model,
            "max_tokens": 2048,
            "thinking": ["type": "adaptive"],
            "messages": [
                ["role": "user", "content": prompt]
            ]
        ]

        var request = URLRequest(url: baseURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        request.timeoutInterval = 60

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AnthropicError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            let body = String(data: data, encoding: .utf8) ?? "Unknown error"
            if httpResponse.statusCode == 401 {
                throw AnthropicError.unauthorized
            }
            throw AnthropicError.apiError(httpResponse.statusCode, body)
        }

        return try parseResponse(data: data)
    }

    private func parseResponse(data: Data) throws -> GeneratedEmail {
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = json["content"] as? [[String: Any]] else {
            throw AnthropicError.parseError("Unexpected response format")
        }

        // Find the text block (adaptive thinking may include a thinking block first)
        guard let textBlock = content.first(where: { ($0["type"] as? String) == "text" }),
              let text = textBlock["text"] as? String else {
            throw AnthropicError.parseError("No text content in response")
        }

        return try parseEmailJSON(from: text)
    }

    private func parseEmailJSON(from text: String) throws -> GeneratedEmail {
        // Extract the JSON object from the response
        guard let startIdx = text.firstIndex(of: "{"),
              let endIdx = text.lastIndex(of: "}") else {
            // Fallback: treat whole response as body
            return GeneratedEmail(subject: "Summary from conversation", body: text)
        }

        let jsonString = String(text[startIdx...endIdx])
        guard let jsonData = jsonString.data(using: .utf8),
              let dict = try? JSONSerialization.jsonObject(with: jsonData) as? [String: String],
              let subject = dict["subject"],
              let body = dict["body"] else {
            return GeneratedEmail(subject: "Summary from conversation", body: text)
        }

        return GeneratedEmail(subject: subject, body: body)
    }
}

enum AnthropicError: LocalizedError {
    case invalidResponse
    case unauthorized
    case apiError(Int, String)
    case parseError(String)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid response from server."
        case .unauthorized:
            return "Invalid API key. Check your key in Settings."
        case .apiError(let code, _):
            return "API error \(code). Check your API key and try again."
        case .parseError(let msg):
            return "Could not parse response: \(msg)"
        }
    }
}
