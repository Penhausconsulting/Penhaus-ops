//
//  Item.swift
//  PromptStudio
//

import Foundation
import SwiftData

@Model
final class Prompt {
    var id: UUID
    var title: String
    var category: String
    var modelName: String
    var body: String
    var isFavorite: Bool
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        category: String,
        modelName: String,
        body: String,
        isFavorite: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.modelName = modelName
        self.body = body
        self.isFavorite = isFavorite
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
