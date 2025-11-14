//
//  ChatMessage.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import Foundation
import SwiftData

@Model
final class ChatMessage {
    @Attribute(.unique) var id: String
    var type: MessageType
    var content: String
    var timestamp: Date
    var minute: Minute?

    init(
        id: String = UUID().uuidString,
        type: MessageType,
        content: String,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.type = type
        self.content = content
        self.timestamp = timestamp
    }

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
