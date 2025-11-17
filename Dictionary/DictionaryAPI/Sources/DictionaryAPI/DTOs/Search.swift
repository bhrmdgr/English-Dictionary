//
//  Search.swift
//  DictionaryAPI
//


import Foundation

public struct SearchEntry: Decodable {
    public let word: String
    public let phonetic: String?
    public let phonetics: [Phonetic]?
    public let meanings: [Meaning]
    public let sourceUrls: [String]?
    
    public init(word: String,
                    phonetic: String?,
                    phonetics: [Phonetic]?,
                    meanings: [Meaning],
                    sourceUrls: [String]?) {
            self.word = word
            self.phonetic = phonetic
            self.phonetics = phonetics
            self.meanings = meanings
            self.sourceUrls = sourceUrls
        }
}

public struct Phonetic: Decodable {
    public let text: String?
    public let audio: String?
}

public struct Meaning: Decodable {
    public let partOfSpeech: String
    public let definitions: [Definition]
    public let synonyms: [String]?
    public let antonyms: [String]?
}

public struct Definition: Decodable {
    public let definition: String
    public let example: String?
    public let synonyms: [String]?
    public let antonyms: [String]?
}
