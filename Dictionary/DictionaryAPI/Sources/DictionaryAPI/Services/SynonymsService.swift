//
//  SynonymsService.swift
//  DictionaryAPI
//

import Foundation
import Alamofire

public protocol SynonymsServiceProtocol {
    func synonyms(of word: String, max: Int, completion: @escaping (Result<[String], Error>) -> Void)
    func synonymsRaw(of word: String, max: Int, completion: @escaping (Result<[DatamuseWord], Error>) -> Void)
}

public final class SynonymsService: SynonymsServiceProtocol {

    public init() {}

    public func synonyms(of word: String,
                         max: Int = 10,
                         completion: @escaping (Result<[String], Error>) -> Void) {
        request(word: word, max: max) { result in
            completion(result.map { $0.map(\.word) })
        }
    }

    public func synonymsRaw(of word: String,
                            max: Int = 25,
                            completion: @escaping (Result<[DatamuseWord], Error>) -> Void) {
        request(word: word, max: max, completion: completion)
    }


    private func request(word: String,
                         max: Int,
                         completion: @escaping (Result<[DatamuseWord], Error>) -> Void) {

        let trimmed = word.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            completion(.success([]))
            return
        }

        let clampedMax = max < 1 ? 1 : (max > 1000 ? 1000 : max)
        let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? trimmed
        let url = "https://api.datamuse.com/words?rel_syn=\(encoded)&max=\(clampedMax)"

        AF.request(url)
            .validate(statusCode: 200..<300)
            .responseDecodable(of: [DatamuseWord].self) { response in
                switch response.result {
                case .success(let items):
                    completion(.success(items))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
}
