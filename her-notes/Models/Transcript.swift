//
//  Transcript.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import Foundation

struct Transcript: Codable, Hashable {
    let speakers: [Speaker]
    let entries: [TranscriptEntry]
    let language: String
    let confidence: Double
}

struct Speaker: Identifiable, Codable, Hashable {
    let id: Int
    var name: String
    let color: String
    let totalDuration: TimeInterval
    let segmentCount: Int
}

struct TranscriptEntry: Identifiable, Codable, Hashable {
    let id: String
    let speakerId: Int
    let speakerName: String
    let timestamp: TimeInterval  // seconds from start
    let timestampDisplay: String  // "00:04"
    let text: String
    let startTime: TimeInterval
    let endTime: TimeInterval
    let confidence: Double
}
