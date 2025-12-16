//
//  WatchlistView.swift
//  CryptoTracker
//
//  Екран моніторингу обраних криптовалют
//

import SwiftUI

struct WatchlistView: View {
    
    @StateObject private var viewModel = WatchlistViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                if viewModel.isLoading {
                    LoadingView()
                } else if let errorMessage = viewModel.errorMessage {
                    ErrorView(message: errorMessage) {
                        Task {
                            await viewModel.fetchWatchlistCoins()
                        }
                    }
                } else if viewModel.watchlistCoins.isEmpty {
                    WatchlistEmptyView()
                } else {
                    List {
                        ForEach(viewModel.watchlistCoins) { coin in
                            CryptoRowView(coin: coin, isInWatchlist: true)
                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        withAnimation {
                                            viewModel.removeFromWatchlist(coin: coin)
                                        }
                                    } label: {
                                        Label("Видалити", systemImage: "trash.fill")
                                    }
                                }
                        }
                        .onDelete { indexSet in
                            indexSet.forEach { index in
                                let coin = viewModel.watchlistCoins[index]
                                viewModel.removeFromWatchlist(coin: coin)
                            }
                        }
                    }
                    .listStyle(.plain)
                    .refreshable {
                        await viewModel.refreshWatchlist()
                    }
                }
            }
            .navigationTitle("Моніторинг")
            .toolbar {
                if !viewModel.watchlistCoins.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(role: .destructive) {
                            viewModel.clearWatchlist()
                        } label: {
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                        }
                    }
                }
            }
        }
        .task {
            await viewModel.fetchWatchlistCoins()
        }
    }
}

struct WatchlistEmptyView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "star.slash")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("Список порожній")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Додайте криптовалюти до моніторингу,\nнатиснувши на них у списку або свайпнувши вліво")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Image(systemName: "hand.tap.fill")
                .font(.system(size: 40))
                .foregroundColor(.blue)
                .padding(.top, 10)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

@MainActor
class WatchlistViewModel: ObservableObject {
    
    @Published var watchlistCoins: [CryptoCoin] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let networkService = NetworkService.shared
    private let storageService = LocalStorageService.shared
    private var lastRefreshTime: Date?
    private let minimumRefreshInterval: TimeInterval = 5.0 // 5 секунд
    
    func fetchWatchlistCoins() async {
        isLoading = true
        errorMessage = nil
        
        let watchlistIds = storageService.getWatchlist()
        
        if watchlistIds.isEmpty {
            self.watchlistCoins = []
            isLoading = false
            return
        }
        
        do {
            let allCoins = try await networkService.fetchTopCoins()
            
            self.watchlistCoins = allCoins.filter { coin in
                watchlistIds.contains(coin.id)
            }
            self.lastRefreshTime = Date()
        } catch {
            self.errorMessage = error.localizedDescription
            print("Помилка завантаження watchlist: \(error)")
        }
        
        isLoading = false
    }
    
    func removeFromWatchlist(coin: CryptoCoin) {
        storageService.removeFromWatchlist(coinId: coin.id)
        watchlistCoins.removeAll { $0.id == coin.id }
    }
    
    func clearWatchlist() {
        storageService.clearWatchlist()
        watchlistCoins.removeAll()
    }
    
    func refreshWatchlist() async {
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
        
        await fetchWatchlistCoins()
    }
}

struct WatchlistView_Previews: PreviewProvider {
    static var previews: some View {
        WatchlistView()
    }
}
