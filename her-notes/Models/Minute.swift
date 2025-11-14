//
//  Minute.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import Foundation

struct Minute: Identifiable, Codable, Hashable {
    let id: String
    var title: String
    let createdAt: Date
    let duration: TimeInterval  // in seconds
    let audioUrl: URL?
    var status: ProcessingStatus
    var processingProgress: ProcessingProgress?
    var notes: Notes?
    var transcript: Transcript?
    var tags: [String]
    let metadata: MinuteMetadata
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
