//
//  LocalStorageService.swift
//  CryptoTracker
//
//  Сервіс для локального збереження даних
//

import Foundation
import UIKit

extension Notification.Name {
    static let watchlistDidChange = Notification.Name("watchlistDidChange")
}

class LocalStorageService {
    
    static let shared = LocalStorageService()
    
    private let defaults = UserDefaults.standard
    
    private init() {}
    

    func getWatchlist() -> [String] {
        return defaults.stringArray(forKey: Constants.UserDefaultsKeys.watchlist) ?? []
    }
    
    func addToWatchlist(coinId: String) {
        var watchlist = getWatchlist()
        
        if !watchlist.contains(coinId) {
            watchlist.append(coinId)
            defaults.set(watchlist, forKey: Constants.UserDefaultsKeys.watchlist)
            NotificationCenter.default.post(name: .watchlistDidChange, object: nil)
        }
    }
    
    func removeFromWatchlist(coinId: String) {
        var watchlist = getWatchlist()
        watchlist.removeAll { $0 == coinId }
        defaults.set(watchlist, forKey: Constants.UserDefaultsKeys.watchlist)
        NotificationCenter.default.post(name: .watchlistDidChange, object: nil)
    }
    
    func isInWatchlist(coinId: String) -> Bool {
        return getWatchlist().contains(coinId)
    }
    
    func clearWatchlist() {
        defaults.removeObject(forKey: Constants.UserDefaultsKeys.watchlist)
        NotificationCenter.default.post(name: .watchlistDidChange, object: nil)
    }
    
    func saveUserAvatar(_ image: UIImage) {
        if let imageData = image.jpegData(compressionQuality: 0.8) {
            defaults.set(imageData, forKey: Constants.UserDefaultsKeys.userAvatarData)
        }
    }
    
    func getUserAvatar() -> UIImage? {
        guard let imageData = defaults.data(forKey: Constants.UserDefaultsKeys.userAvatarData) else {
            return nil
        }
        return UIImage(data: imageData)
    }
    
    func removeUserAvatar() {
        defaults.removeObject(forKey: Constants.UserDefaultsKeys.userAvatarData)
    }
    

    func saveUserName(_ name: String) {
        defaults.set(name, forKey: Constants.UserDefaultsKeys.userName)
    }

    func getUserName() -> String? {
        return defaults.string(forKey: Constants.UserDefaultsKeys.userName)
    }
}
