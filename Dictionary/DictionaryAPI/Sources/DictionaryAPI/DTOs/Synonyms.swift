//
//  Synonyms.swift
//  DictionaryAPI
//


import Foundation

public struct DatamuseWord: Decodable, Sendable {
    public let word: String
    public let score: Int?
    public let tags: [String]?
}
