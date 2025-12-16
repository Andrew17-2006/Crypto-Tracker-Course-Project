//
//  TrackingView.swift
//  CryptoTracker
//
//  Екран статистики та аналітики ринку
//

import SwiftUI

struct TrackingView: View {
    
    @StateObject private var viewModel = TrackingViewModel()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if viewModel.isLoading {
                    ProgressView()
                        .scaleEffect(1.5)
                        .padding()
                } else if let stats = viewModel.marketStats {
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Топ-3 криптовалют")
                            .font(.title2)
                            .fontWeight(.bold)
                            .padding(.horizontal)
                        
                        ForEach(Array(stats.topCoins.prefix(3).enumerated()), id: \.element.id) { index, coin in
                            TopCoinCard(coin: coin, rank: index + 1)
                                .padding(.horizontal)
                        }
                    }
                    .padding(.top)
                    
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Топ зміни за 24 години")
                            .font(.title2)
                            .fontWeight(.bold)
                            .padding(.horizontal)
                        
                        HStack(spacing: 15) {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Image(systemName: "arrow.up.circle.fill")
                                        .foregroundColor(.green)
                                    Text("Зростання")
                                        .font(.headline)
                                }
                                
                                if let topGainer = stats.topGainer {
                                    MiniCoinCard(coin: topGainer)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green.opacity(0.1))
                            .cornerRadius(12)
                            
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Image(systemName: "arrow.down.circle.fill")
                                        .foregroundColor(.red)
                                    Text("Падіння")
                                        .font(.headline)
                                }
                                
                                if let topLoser = stats.topLoser {
                                    MiniCoinCard(coin: topLoser)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)
                    }
                    
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Статистика ринку")
                            .font(.title2)
                            .fontWeight(.bold)
                            .padding(.horizontal)
                        
                        VStack(spacing: 12) {
                            StatRow(
                                icon: "bitcoinsign.circle.fill",
                                title: "Всього монет",
                                value: "\(stats.totalCoins)",
                                color: .orange
                            )
                            
                            StatRow(
                                icon: "chart.bar.fill",
                                title: "Середня ціна",
                                value: stats.averagePrice.toCurrency(),
                                color: .blue
                            )
                            
                            StatRow(
                                icon: "arrow.up.arrow.down",
                                title: "Середня зміна",
                                value: stats.averageChange.toPercentage(),
                                color: stats.averageChange >= 0 ? .green : .red
                            )
                            
                            StatRow(
                                icon: "dollarsign.circle.fill",
                                title: "Загальна капіталізація",
                                value: stats.totalMarketCap.toAbbreviated(),
                                color: .purple
                            )
                        }
                        .padding(.horizontal)
                    }
                    
                    Spacer(minLength: 20)
                } else {
                    Text("Не вдалося завантажити статистику")
                        .foregroundColor(.secondary)
                        .padding()
                }
            }
        }
        .navigationTitle("Трекінг")
        .navigationBarTitleDisplayMode(.large)
        .refreshable {
            await viewModel.fetchMarketStats()
        }
        .task {
            await viewModel.fetchMarketStats()
        }
    }
}

struct TopCoinCard: View {
    let coin: CryptoCoin
    let rank: Int
    
    var body: some View {
        HStack(spacing: 15) {
            Text("\(rank)")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.secondary)
                .frame(width: 40)
            
            CryptoIconView(imageURL: coin.image)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(coin.name)
                    .font(.headline)
                Text(coin.symbol.uppercased())
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(coin.currentPrice.toCurrency())
                    .font(.headline)
                
                HStack(spacing: 4) {
                    Image(systemName: coin.isPriceUp ? "arrow.up" : "arrow.down")
                        .font(.caption)
                    Text(coin.priceChangePercentage24h?.toPercentage() ?? "N/A")
                        .font(.subheadline)
                }
                .foregroundColor(coin.isPriceUp ? .green : .red)
            }
        }
        .padding()
        .background(Color.rowBackground)
        .cornerRadius(12)
    }
}

struct MiniCoinCard: View {
    let coin: CryptoCoin
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(coin.symbol.uppercased())
                .font(.headline)
                .fontWeight(.bold)
            
            Text(coin.name)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(coin.priceChangePercentage24h?.toPercentage() ?? "N/A")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(coin.isPriceUp ? .green : .red)
        }
    }
}

struct StatRow: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            
            Spacer()
        }
        .padding()
        .background(Color.rowBackground)
        .cornerRadius(10)
    }
}

struct MarketStats {
    let topCoins: [CryptoCoin]
    let topGainer: CryptoCoin?
    let topLoser: CryptoCoin?
    let totalCoins: Int
    let averagePrice: Double
    let averageChange: Double
    let totalMarketCap: Double
}

@MainActor
class TrackingViewModel: ObservableObject {
    
    @Published var marketStats: MarketStats?
    @Published var isLoading: Bool = false
    
    private let networkService = NetworkService.shared
    
    func fetchMarketStats() async {
        isLoading = true
        
        do {
            let coins = try await networkService.fetchTopCoins()
            
            let topGainer = coins.max {
                ($0.priceChangePercentage24h ?? 0) < ($1.priceChangePercentage24h ?? 0)
            }
            
            let topLoser = coins.min {
                ($0.priceChangePercentage24h ?? 0) < ($1.priceChangePercentage24h ?? 0)
            }
            
            let averagePrice = coins.reduce(0.0) { $0 + $1.currentPrice } / Double(coins.count)
            
            let averageChange = coins.reduce(0.0) { $0 + ($1.priceChangePercentage24h ?? 0) } / Double(coins.count)
            
            let totalMarketCap = coins.reduce(0.0) { $0 + ($1.marketCap ?? 0) }
            
            self.marketStats = MarketStats(
                topCoins: coins,
                topGainer: topGainer,
                topLoser: topLoser,
                totalCoins: coins.count,
                averagePrice: averagePrice,
                averageChange: averageChange,
                totalMarketCap: totalMarketCap
            )
        } catch {
            print("Помилка завантаження статистики: \(error)")
        }
        
        isLoading = false
    }
}
