//
//  SearchView.swift
//  CryptoTracker
//
//  Екран пошуку криптовалют
//

import SwiftUI

struct SearchView: View {
    
    @StateObject private var viewModel = CryptoListViewModel()
    @State private var searchText = ""
    @FocusState private var isSearchFocused: Bool
    @State private var refreshID = UUID()
    
    private var filteredCoins: [CryptoCoin] {
        if searchText.isEmpty {
            return viewModel.coins
        } else {
            return viewModel.coins.filter { coin in
                coin.name.lowercased().contains(searchText.lowercased()) ||
                coin.symbol.lowercased().contains(searchText.lowercased())
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    
                    TextField("Пошук криптовалют...", text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                        .focused($isSearchFocused)
                        .autocorrectionDisabled()
                    
                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding(12)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding(.horizontal)
                .padding(.top, 8)
                
                if viewModel.isLoading && viewModel.coins.isEmpty {
                    LoadingView()
                } else if let errorMessage = viewModel.errorMessage {
                    ErrorView(message: errorMessage) {
                        Task {
                            await viewModel.fetchCoins()
                        }
                    }
                } else if searchText.isEmpty {

                    SearchEmptyStateView()
                } else if filteredCoins.isEmpty {

                    SearchNotFoundView(searchText: searchText)
                } else {

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Знайдено: \(filteredCoins.count)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                            .padding(.top, 8)
                        
                        List {
                            ForEach(filteredCoins) { coin in
                                CryptoRowView(
                                    coin: coin,
                                    isInWatchlist: viewModel.isInWatchlist(coinId: coin.id)
                                )
                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    if !viewModel.isInWatchlist(coinId: coin.id) {
                                        Button {
                                            viewModel.toggleWatchlist(coin: coin)
                                            refreshID = UUID()
                                        } label: {
                                            Label("Моніторинг", systemImage: "star.fill")
                                        }
                                        .tint(.yellow)
                                    }
                                }
                                .onTapGesture {
                                    viewModel.toggleWatchlist(coin: coin)
                                    refreshID = UUID()
                                }
                            }
                        }
                        .id(refreshID)
                        .listStyle(.plain)
                    }
                }
            }
            .navigationTitle("Пошук")
            .onAppear {
                isSearchFocused = true
                if viewModel.coins.isEmpty {
                    Task {
                        await viewModel.fetchCoins()
                    }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .watchlistDidChange)) { _ in
                refreshID = UUID()
            }
        }
    }
}

struct SearchEmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "magnifyingglass.circle.fill")
                .font(.system(size: 70))
                .foregroundColor(.blue)
            
            Text("Почніть пошук")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Введіть назву або символ криптовалюти\nдля пошуку")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(.blue)
                    Text("Приклади: Bitcoin, ETH, BTC")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                    Text("Додавайте до моніторингу одним кліком")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(10)
            .padding(.horizontal)
            .padding(.top, 10)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

struct SearchNotFoundView: View {
    let searchText: String
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("Нічого не знайдено")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Немає результатів для \"\(searchText)\"")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Text("Спробуйте інший запит")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}
