//
//  SearchResponse.swift
//  DictionaryAPI
//

import Foundation

public struct SearchResponse: Decodable {
    let results: [Meaning]

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let entries = try container.decode([SearchEntry].self)
        self.results = entries.flatMap { $0.meanings }
    }
}
