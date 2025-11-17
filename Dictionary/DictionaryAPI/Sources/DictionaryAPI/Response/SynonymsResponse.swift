//
//  SynonymResponse.swift
//  DictionaryAPI
//

import Foundation

public struct SynonymsResponse: Decodable, Equatable, Sendable {
    public let words: [String]

    public init(words: [String]) { self.words = words }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let items = try container.decode([DatamuseWord].self)
        self.words = items.map { $0.word }
    }
}
