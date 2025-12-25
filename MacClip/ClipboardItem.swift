//
//  ClipboardItem.swift
//  MacClip
//
//  Created by kiennd on 25/12/25.
//

import Foundation

struct ClipboardItem: Identifiable, Codable {
    let id: UUID
    let content: String
    let timestamp: Date
    
    init(content: String) {
        self.id = UUID()
        self.content = content
        self.timestamp = Date()
    }
}

