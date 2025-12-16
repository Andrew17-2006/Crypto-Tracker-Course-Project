//
//  NetworkService.swift
//  CryptoTracker
//
//  Сервіс для мережевих запитів до CoinGecko API
//

import Foundation

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case requestFailed
    case decodingFailed
    case noData
    case serverError(statusCode: Int)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Невірний URL"
        case .requestFailed:
            return "Помилка запиту"
        case .decodingFailed:
            return "Помилка обробки даних"
        case .noData:
            return "Дані не отримано"
        case .serverError(let statusCode):
            return "Помилка сервера: \(statusCode)"
        }
    }
}

class NetworkService {
    
    static let shared = NetworkService()
    
    private init() {}
    

    func fetchTopCoins() async throws -> [CryptoCoin] {

        guard let url = URL(string: Constants.API.topCoinsURL) else {
            throw NetworkError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.requestFailed
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.serverError(statusCode: httpResponse.statusCode)
        }
        
        do {
            let decoder = JSONDecoder()
            let coins = try decoder.decode([CryptoCoin].self, from: data)
            return coins
        } catch {
            print("Декодування помилка: \(error)")
            throw NetworkError.decodingFailed
        }
    }
    
    func fetch<T: Decodable>(url: String, type: T.Type) async throws -> T {
        guard let url = URL(string: url) else {
            throw NetworkError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.requestFailed
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.serverError(statusCode: httpResponse.statusCode)
        }
        
        do {
            let decoder = JSONDecoder()
            let decodedData = try decoder.decode(T.self, from: data)
            return decodedData
        } catch {
            print("Декодування помилка: \(error)")
            throw NetworkError.decodingFailed
        }
    }
}
