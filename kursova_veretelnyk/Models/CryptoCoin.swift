//
//  CryptoCoin.swift
//  CryptoTracker
//
//  Model для декодування даних з CoinGecko API
//

import Foundation

struct CryptoCoin: Codable, Identifiable {
    let id: String
    let symbol: String
    let name: String
    let image: String?
    let currentPrice: Double
    let priceChangePercentage24h: Double?
    let marketCap: Double?
    let totalVolume: Double?
    
    // Coding Keys для відповідності з JSON від API
    enum CodingKeys: String, CodingKey {
        case id
        case symbol
        case name
        case image
        case currentPrice = "current_price"
        case priceChangePercentage24h = "price_change_percentage_24h"
        case marketCap = "market_cap"
        case totalVolume = "total_volume"
    }
    
    // Допоміжні computed properties
    var formattedPrice: String {
        return String(format: "$%.2f", currentPrice)
    }
    
    var formattedPriceChange: String {
        guard let change = priceChangePercentage24h else { return "N/A" }
        let sign = change >= 0 ? "+" : ""
        return String(format: "%@%.2f%%", sign, change)
    }
    
    var isPriceUp: Bool {
        return (priceChangePercentage24h ?? 0) >= 0
    }
}

// Для тестування та preview
extension CryptoCoin {
    static var example: CryptoCoin {
        CryptoCoin(
            id: "bitcoin",
            symbol: "btc",
            name: "Bitcoin",
            image: "https://assets.coingecko.com/coins/images/1/large/bitcoin.png",
            currentPrice: 43250.50,
            priceChangePercentage24h: 2.5,
            marketCap: 850000000000,
            totalVolume: 25000000000
        )
    }
    
    static var exampleDown: CryptoCoin {
        CryptoCoin(
            id: "ethereum",
            symbol: "eth",
            name: "Ethereum",
            image: "https://assets.coingecko.com/coins/images/279/large/ethereum.png",
            currentPrice: 2280.75,
            priceChangePercentage24h: -1.8,
            marketCap: 275000000000,
            totalVolume: 15000000000
        )
    }
}
