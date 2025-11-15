//
//  Minute.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import Foundation
import SwiftData

@Model
final class Minute {
    @Attribute(.unique) var id: String
    var title: String
    var createdAt: Date
    var duration: TimeInterval  // in seconds
    var audioUrl: URL?
    var status: ProcessingStatus
    var processingProgress: ProcessingProgress?
    var notes: Notes?
    var transcript: Transcript?
    @Transient var tags: [String] = []
    var metadata: MinuteMetadata

    @Relationship(deleteRule: .cascade) var chatMessages: [ChatMessage] = []

    init(
        id: String = UUID().uuidString,
        title: String,
        createdAt: Date = Date(),
        duration: TimeInterval,
        audioUrl: URL? = nil,
        status: ProcessingStatus = .uploading,
        processingProgress: ProcessingProgress? = nil,
        notes: Notes? = nil,
        transcript: Transcript? = nil,
        tags: [String] = [],
        metadata: MinuteMetadata
    ) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.duration = duration
        self.audioUrl = audioUrl
        self.status = status
        self.processingProgress = processingProgress
        self.notes = notes
        self.transcript = transcript
        self.tags = tags
        self.metadata = metadata
    }
}

enum ProcessingStatus: String, Codable, Hashable {
    case uploading
    case processing
    case completed
    case failed
}

struct ProcessingProgress: Codable, Hashable {
    let currentStep: Int
    let totalSteps: Int
    let percentage: Double
    let stepName: String
}

struct Notes: Codable, Hashable {
    let markdown: String
    let sections: [Section]
}

struct Section: Codable, Identifiable, Hashable {
    let id: String
    let type: SectionType
    let content: String
    let level: Int?  // for headings
    let items: [String]?  // for lists

    enum SectionType: String, Codable, Hashable {
        case heading
        case paragraph
        case list
    }
}

struct MinuteMetadata: Codable, Hashable {
    let recordingDate: Date
    let fileSize: Int64
    let source: Source

    enum Source: String, Codable, Hashable {
        case recording
        case upload
        case youtube
    }
}
