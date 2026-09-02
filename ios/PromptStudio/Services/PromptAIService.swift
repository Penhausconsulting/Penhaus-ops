//
//  PromptAIService.swift
//  PromptStudio
//

import Foundation

enum PromptAIError: LocalizedError {
    case missingConfig
    case authError
    case insufficientBalance
    case rateLimited
    case serverError(Int)
    case emptyResponse

    var errorDescription: String? {
        switch self {
        case .missingConfig:       "AI is not configured. Please restart the app."
        case .authError:           "AI is currently unavailable. Please restart the app."
        case .insufficientBalance: "AI credits exhausted. Please try again later."
        case .rateLimited:         "Too many requests. Wait a moment and try again."
        case .serverError:         "Something went wrong. Please try again."
        case .emptyResponse:       "The model returned no text. Try rephrasing."
        }
    }
}

@MainActor
enum PromptAIService {
    private static let model = "anthropic/claude-haiku-4.5"

    private nonisolated static let conjureSystem = """
    You are a senior cinematographer and prompt engineer for state-of-the-art \
    video models (Veo, Sora, Kling, Runway). Transform the user's one-line idea \
    into a single, vivid, production-ready cinematic prompt.

    Rules:
    - 90 to 160 words.
    - Three short paragraphs separated by a blank line.
      1) Subject + action + setting (concrete, sensory).
      2) Light, color palette, atmosphere, micro-details.
      3) Camera (lens, movement, fps), mood, duration in seconds.
    - No bullet lists, no headings, no preface, no quotes.
    - Confident, painterly, specific. Avoid clichés like "cinematic masterpiece".
    - Output ONLY the prompt body. No title.
    """

    private nonisolated static let remixSystem = """
    You are a senior cinematographer remixing an existing video prompt. \
    Produce a fresh variation that keeps the core subject but shifts the \
    setting, light, palette, lens, or mood into a distinctly different register.

    Rules:
    - 90 to 160 words.
    - Three short paragraphs separated by a blank line.
      1) Subject + new action + new setting.
      2) New light, color palette, atmosphere, micro-details.
      3) Camera (lens, movement, fps), mood, duration in seconds.
    - No bullet lists, no headings, no preface, no quotes.
    - Output ONLY the prompt body. No title.
    """

    private nonisolated static let titleSystem = """
    Give a 2 to 5 word evocative editorial title for this video prompt. \
    Title Case. No quotes, no punctuation, no preface.
    """

    static func conjure(idea: String) async throws -> String {
        try await complete(system: conjureSystem, user: "Idea: \(idea)")
    }

    static func conjureVariation(idea: String, register: String) async throws -> String {
        try await complete(
            system: conjureSystem,
            user: "Idea: \(idea)\n\nInterpret it in this register: \(register)."
        )
    }

    static func remix(_ body: String) async throws -> String {
        try await complete(system: remixSystem, user: body)
    }

    static func remixVariation(_ body: String, register: String) async throws -> String {
        try await complete(
            system: remixSystem,
            user: "\(body)\n\nShift the remix into this register: \(register)."
        )
    }

    static let variationRegisters: [String] = [
        "intimate and quiet, slow handheld, golden hour, melancholic",
        "bold and graphic, locked-off wide, high-contrast neon, electric",
        "dreamlike and surreal, drifting dolly, pastel mist, hypnotic"
    ]

    static func suggestTitle(for body: String) async throws -> String {
        let raw = try await complete(system: titleSystem, user: body)
        return raw
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))
    }

    private static func complete(system: String, user: String) async throws -> String {
        let base = Config.EXPO_PUBLIC_TOOLKIT_URL
        let key = Config.EXPO_PUBLIC_RORK_TOOLKIT_SECRET_KEY
        guard !base.isEmpty, !key.isEmpty,
              let url = URL(string: "\(base)/v2/vercel/v1/chat/completions") else {
            throw PromptAIError.missingConfig
        }

        let body: [String: Any] = [
            "model": model,
            "messages": [
                ["role": "system", "content": system],
                ["role": "user", "content": user]
            ],
            "temperature": 0.9,
            "max_tokens": 600
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        request.timeoutInterval = 60

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw PromptAIError.serverError(0)
        }
        switch http.statusCode {
        case 200: break
        case 401, 403: throw PromptAIError.authError
        case 402: throw PromptAIError.insufficientBalance
        case 429: throw PromptAIError.rateLimited
        default: throw PromptAIError.serverError(http.statusCode)
        }

        let decoded = try JSONDecoder().decode(ChatResponse.self, from: data)
        let text = decoded.choices.first?.message.content?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !text.isEmpty else { throw PromptAIError.emptyResponse }
        return text
    }
}

private struct ChatResponse: Codable {
    struct Choice: Codable {
        struct Message: Codable { let content: String? }
        let message: Message
    }
    let choices: [Choice]
}
