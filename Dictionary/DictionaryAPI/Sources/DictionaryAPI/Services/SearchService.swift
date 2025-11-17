//
//  SearchService.swift
//  DictionaryAPI
//


import Foundation
import Alamofire

public protocol SearchServiceProtocol {
    func search(word: String, completion: @escaping (Result<[Meaning], Error>) -> Void)
    func searchEntries(word: String, completion: @escaping (Result<[SearchEntry], Error>) -> Void)
}

public final class SearchService: SearchServiceProtocol {

    public init() {}

    public func search(word: String,
                       completion: @escaping (Result<[Meaning], Error>) -> Void) {
        searchEntries(word: word) { result in
            completion(result.map { $0.flatMap { $0.meanings } })
        }
    }

    public func searchEntries(word: String,
                              completion: @escaping (Result<[SearchEntry], Error>) -> Void) {
        let encoded = word.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? word
        let urlString = "https://api.dictionaryapi.dev/api/v2/entries/en/\(encoded)"

        AF.request(urlString)
            .validate()
            .responseData { response in
                switch response.result {
                case .success(let data):
                    do {
                        let decoder = Decoders.dateDecoders 
                        let entries = try decoder.decode([SearchEntry].self, from: data)
                        completion(.success(entries))
                    } catch {
                        completion(.failure(error))
                    }
                case .failure(let err):
                    completion(.failure(err))
                }
            }
    }
}
