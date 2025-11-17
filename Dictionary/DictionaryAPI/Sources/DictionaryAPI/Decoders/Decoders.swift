//
//  Decoders.swift
//  DictionaryAPI
//


import Foundation

public enum Decoders {
    static let dateDecoders: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    public static let json: JSONDecoder = {
        dateDecoders
    }()
}
