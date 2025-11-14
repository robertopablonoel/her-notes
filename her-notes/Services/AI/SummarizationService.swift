//
//  SummarizationService.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import Foundation

// MARK: - Summarization Service
@MainActor
final class SummarizationService {
    static let shared = SummarizationService()

    private let openAIService = OpenAIService.shared

    private init() {}

    // MARK: - Public Methods

    /// Generate structured meeting minutes from a transcript
    func summarize(transcript: Transcript) async throws -> Notes {
        // Convert transcript to text
        let transcriptText = transcript.entries.map { entry in
            "[\(entry.timestampDisplay)] \(entry.speakerName): \(entry.text)"
        }.joined(separator: "\n\n")

        // Generate minutes using OpenAI
        let minutesMarkdown = try await openAIService.generateMinutes(from: transcriptText)

        // Parse the markdown into structured notes
        let notes = parseMarkdownToNotes(minutesMarkdown)

        return notes
    }

    /// Summarize with progress updates
    func summarizeWithProgress(
        transcript: Transcript,
        progressHandler: @escaping (Double) -> Void
    ) async throws -> Notes {
        progressHandler(0.1)

        let notes = try await summarize(transcript: transcript)

        progressHandler(1.0)

        return notes
    }

    // MARK: - Helper Methods

    /// Parse GPT-generated markdown into structured Notes
    private func parseMarkdownToNotes(_ markdown: String) -> Notes {
        var sections: [Section] = []

        // Split into sections
        let sectionComponents = markdown.components(separatedBy: "\n##")

        for (index, sectionText) in sectionComponents.enumerated() {
            let lines = sectionText.components(separatedBy: "\n").filter { !$0.isEmpty }
            guard let firstLine = lines.first else { continue }

            let sectionTitle = firstLine.trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: "#", with: "")
                .replacingOccurrences(of: "**", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)

            let content = Array(lines.dropFirst())

            // Create heading section
            sections.append(Section(
                id: "section-\(index)-heading",
                type: .heading,
                content: sectionTitle,
                level: 2,
                items: nil
            ))

            // Parse content
            let listItems = parseListItems(from: content)
            if !listItems.isEmpty {
                // Create list section
                sections.append(Section(
                    id: "section-\(index)-list",
                    type: .list,
                    content: "",
                    level: nil,
                    items: listItems
                ))
            } else {
                // Create paragraph section
                let paragraphContent = content.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
                if !paragraphContent.isEmpty {
                    sections.append(Section(
                        id: "section-\(index)-paragraph",
                        type: .paragraph,
                        content: paragraphContent,
                        level: nil,
                        items: nil
                    ))
                }
            }
        }

        return Notes(
            markdown: markdown,
            sections: sections
        )
    }

    /// Parse list items from markdown
    private func parseListItems(from lines: [String]) -> [String] {
        return lines.compactMap { line in
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.starts(with: "-") || trimmed.starts(with: "*") || trimmed.starts(with: "•") {
                return trimmed.dropFirst().trimmingCharacters(in: .whitespacesAndNewlines)
            }
            return nil
        }
    }

    // MARK: - Custom Summarization

    /// Generate a custom summary based on specific instructions
    func customSummarize(
        transcript: Transcript,
        instructions: String
    ) async throws -> String {
        let transcriptText = transcript.entries.map { entry in
            "[\(entry.timestampDisplay)] \(entry.speakerName): \(entry.text)"
        }.joined(separator: "\n\n")

        let messages = [
            ChatCompletionRequest.Message(
                role: "system",
                content: "You are a helpful assistant that summarizes meeting transcripts based on user instructions."
            ),
            ChatCompletionRequest.Message(
                role: "user",
                content: "Transcript:\n\(transcriptText)\n\nInstructions:\n\(instructions)"
            )
        ]

        return try await openAIService.chatCompletion(messages: messages)
    }
}
