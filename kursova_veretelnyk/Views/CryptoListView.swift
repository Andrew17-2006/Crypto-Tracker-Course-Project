//
//  CryptoListView.swift
//  CryptoTracker
//
//  Головний екран зі списком криптовалют
//

import SwiftUI

struct CryptoListView: View {
    
    @StateObject private var viewModel = CryptoListViewModel()
    @State private var showingSortOptions = false
    @State private var refreshID = UUID() // Для оновлення UI
    
    var body: some View {
        NavigationView {
            ZStack {
                // Основний контент
                VStack(spacing: 0) {
                    // Список криптовалют
                    if viewModel.isLoading && viewModel.coins.isEmpty {
                        // Індикатор завантаження
                        LoadingView()
                    } else if let errorMessage = viewModel.errorMessage {
                        // Помилка
                        ErrorView(message: errorMessage) {
                            Task {
                                await viewModel.fetchCoins()
                            }
                        }
                    } else if viewModel.filteredCoins.isEmpty {
                        // Порожній список
                        EmptyStateView()
                    } else {
                        // Список
                        List {
                            ForEach(viewModel.filteredCoins) { coin in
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
                                            refreshID = UUID() // Оновити UI
                                        } label: {
                                            Label("Моніторинг", systemImage: "star.fill")
                                        }
                                        .tint(.yellow)
                                    }
                                }
                                .onTapGesture {
                                    viewModel.toggleWatchlist(coin: coin)
                                    refreshID = UUID() // Оновити UI
                                }
                            }
                        }
                        .id(refreshID) // Прив'язка до refreshID
                        .listStyle(.plain)
                        .refreshable {
                            await viewModel.refreshCoins()
                        }
                    }
                }
                
                // Оверлей індикатора завантаження при оновленні
                if viewModel.isLoading && !viewModel.coins.isEmpty {
                    Color.black.opacity(0.2)
                        .ignoresSafeArea()
                    ProgressView()
                        .scaleEffect(1.5)
                }
            }
            .navigationTitle("Криптовалюти")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingSortOptions = true
                    } label: {
                        Image(systemName: "arrow.up.arrow.down")
                            .font(.headline)
                    }
                }
            }
            .confirmationDialog("Сортування", isPresented: $showingSortOptions, titleVisibility: .visible) {
                ForEach(Constants.SortOption.allCases, id: \.self) { option in
                    Button(option.rawValue) {
                        viewModel.changeSortOption(to: option)
                    }
                }
            }
        }
        .task {
            if viewModel.coins.isEmpty {
                await viewModel.fetchCoins()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .watchlistDidChange)) { _ in
            refreshID = UUID()
        }
    }
}

// MARK: - Search Bar
struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("Пошук криптовалют...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(10)
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

// MARK: - Loading View
struct LoadingView: View {
    var body: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Завантаження...")
                .font(.headline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct ErrorView: View {
    let message: String
    let retryAction: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 50))
                .foregroundColor(.red)
            
            Text("Помилка")
                .font(.title2)
                .fontWeight(.bold)
            
            Text(message)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Спробувати знову") {
                retryAction()
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 50))
                .foregroundColor(.gray)
            
            Text("Нічого не знайдено")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Спробуйте інший пошуковий запит")
                .font(.body)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}
