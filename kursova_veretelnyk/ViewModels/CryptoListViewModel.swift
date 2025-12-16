//
//  CryptoListViewModel.swift
//  CryptoTracker
//
//  ViewModel для управління списком криптовалют
//

import Foundation
import Combine

@MainActor
class CryptoListViewModel: ObservableObject {
    
    @Published var coins: [CryptoCoin] = []
    @Published var filteredCoins: [CryptoCoin] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var selectedSortOption: Constants.SortOption = .default
    @Published var searchText: String = "" {
        didSet {
            filterCoins()
        }
    }
    

    private let networkService = NetworkService.shared
    private let storageService = LocalStorageService.shared
    private var cancellables = Set<AnyCancellable>()
    private var lastRefreshTime: Date?
    private let minimumRefreshInterval: TimeInterval = 5.0 // 5 секунд
    

    init() {
    }
    
    func fetchCoins() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchedCoins = try await networkService.fetchTopCoins()
            self.coins = fetchedCoins
            self.filterCoins()
            self.lastRefreshTime = Date()
        } catch {
            self.errorMessage = error.localizedDescription
            print("Помилка завантаження: \(error)")
        }
        
        isLoading = false
    }
    
    func applySorting() {
        switch selectedSortOption {
        case .priceAscending:
            filteredCoins.sort { $0.currentPrice < $1.currentPrice }
        case .priceDescending:
            filteredCoins.sort { $0.currentPrice > $1.currentPrice }
        case .changeAscending:
            filteredCoins.sort { ($0.priceChangePercentage24h ?? 0) < ($1.priceChangePercentage24h ?? 0) }
        case .changeDescending:
            filteredCoins.sort { ($0.priceChangePercentage24h ?? 0) > ($1.priceChangePercentage24h ?? 0) }
        case .default:
            filteredCoins = coins
        }
    }
    
    func changeSortOption(to option: Constants.SortOption) {
        selectedSortOption = option
        applySorting()
    }
    
    func isInWatchlist(coinId: String) -> Bool {
        return storageService.isInWatchlist(coinId: coinId)
    }
    
    func toggleWatchlist(coin: CryptoCoin) {
        if isInWatchlist(coinId: coin.id) {
            storageService.removeFromWatchlist(coinId: coin.id)
        } else {
            storageService.addToWatchlist(coinId: coin.id)
        }
    }
    
    func refreshCoins() async {
        if let lastRefresh = lastRefreshTime {
            let timeSinceLastRefresh = Date().timeIntervalSince(lastRefresh)
            if timeSinceLastRefresh < minimumRefreshInterval {
                let remainingTime = Int(minimumRefreshInterval - timeSinceLastRefresh)
                self.errorMessage = "Зачекайте ще \(remainingTime) сек. перед оновленням"
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    if self.errorMessage?.contains("Зачекайте") == true {
                        self.errorMessage = nil
                    }
                }
                return
            }
        }
        
        await fetchCoins()
    }
    
    private func filterCoins() {
        if searchText.isEmpty {
            filteredCoins = coins
        } else {
            filteredCoins = coins.filter { coin in
                coin.name.lowercased().contains(searchText.lowercased()) ||
                coin.symbol.lowercased().contains(searchText.lowercased())
            }
        }
        applySorting()
    }
}
