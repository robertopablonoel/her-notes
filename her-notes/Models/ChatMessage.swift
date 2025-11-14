//
//  ChatMessage.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import Foundation

struct ChatMessage: Identifiable, Codable {
    let id: String
    let type: MessageType
    let content: String
    let timestamp: Date

    enum MessageType: String, Codable {
        case ai
        case user
    }
}

struct SuggestedAction: Identifiable, Codable {
    let id: String
    let label: String
    let prompt: String
}
