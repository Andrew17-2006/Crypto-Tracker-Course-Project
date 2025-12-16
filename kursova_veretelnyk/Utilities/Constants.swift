//
//  Constants.swift
//  CryptoTracker
//
//  Константи для API та налаштувань додатку
//

import Foundation

struct Constants {
    
    struct API {
        static let baseURL = "https://api.coingecko.com/api/v3"
        static let coinsMarkets = "/coins/markets"
        
        struct Parameters {
            static let vsCurrency = "usd"
            static let order = "market_cap_desc"
            static let perPage = 20
            static let page = 1
            static let sparkline = false
            static let priceChangePercentage = "24h"
        }
        
        static var topCoinsURL: String {
            return "\(baseURL)\(coinsMarkets)?vs_currency=\(Parameters.vsCurrency)&order=\(Parameters.order)&per_page=\(Parameters.perPage)&page=\(Parameters.page)&sparkline=\(Parameters.sparkline)&price_change_percentage=\(Parameters.priceChangePercentage)"
        }
    }
    
    struct UserDefaultsKeys {
        static let watchlist = "watchlist"
        static let userAvatarData = "userAvatarData"
        static let userName = "userName"
    }
    
    struct UI {
        static let cornerRadius: CGFloat = 12
        static let padding: CGFloat = 16
        static let rowHeight: CGFloat = 70
        static let imageSize: CGFloat = 40
        static let avatarSize: CGFloat = 120
    }
    
    enum SortOption: String, CaseIterable {
        case priceAscending = "Від найдешевших"
        case priceDescending = "Від найдорожчих"
        case changeAscending = "Найбільше падіння"
        case changeDescending = "Набільший ріст"
        case `default` = "За замовчуванням"
    }
}
