import Foundation
#if canImport(FoundationModels)
import FoundationModels
#endif

// On-device AI situation reports via Apple Intelligence (Foundation Models).
// No API key, fully local. Gracefully degrades when unavailable.
enum AIService {
    enum AIError: LocalizedError {
        case unsupported(String)
        var errorDescription: String? { if case .unsupported(let m) = self { return m }; return nil }
    }

    // Human-readable availability, or nil when ready.
    static var unavailableReason: String? {
        #if canImport(FoundationModels)
        if #available(macOS 26.0, *) {
            switch SystemLanguageModel.default.availability {
            case .available: return nil
            case .unavailable(.deviceNotEligible):
                return "This Mac doesn't support Apple Intelligence, so on-device AI reports are unavailable."
            case .unavailable(.appleIntelligenceNotEnabled):
                return "Turn on Apple Intelligence in System Settings to enable on-device AI situation reports."
            case .unavailable(.modelNotReady):
                return "Apple Intelligence is still downloading its model. Try again shortly."
            case .unavailable:
                return "On-device AI is currently unavailable."
            }
        } else {
            return "AI situation reports require macOS 26 or later."
        }
        #else
        return "AI situation reports require macOS 26 or later."
        #endif
    }

    static func situationReport(zone: String, headlines: [String]) async throws -> String {
        #if canImport(FoundationModels)
        if #available(macOS 26.0, *) {
            if let reason = unavailableReason { throw AIError.unsupported(reason) }
            let feed = headlines.prefix(18).map { "• \($0)" }.joined(separator: "\n")
            let instructions = """
            You are a seasoned OSINT intelligence analyst writing a situation report \
            for a monitoring console. Write in clear, factual, neutral prose. Base your \
            report ONLY on the supplied headlines plus widely-known background context; \
            do not invent specific casualty figures or events not implied by the sources. \
            If the headlines are sparse, say so.
            """
            let session = LanguageModelSession(instructions: instructions)
            let prompt = """
            LOCATION: \(zone)

            RECENT HEADLINES:
            \(feed)

            Write a DETAILED situation report on \(zone) with these sections, each a short \
            paragraph:
            1. CURRENT SITUATION — the overall state of affairs right now.
            2. KEY DEVELOPMENTS — the most significant recent events from the headlines.
            3. ACTORS — the main parties, forces, or governments involved.
            4. HUMANITARIAN & CIVILIAN IMPACT — effects on the population where indicated.
            5. OUTLOOK — plausible near-term trajectory, clearly framed as assessment.

            Be thorough and specific. End with: "Assessment based on recent public news headlines."
            """
            let options = GenerationOptions(temperature: 0.4)
            let response = try await session.respond(to: prompt, options: options)
            return response.content
        } else {
            throw AIError.unsupported("AI situation reports require macOS 26 or later.")
        }
        #else
        throw AIError.unsupported("AI situation reports require macOS 26 or later.")
        #endif
    }
}
