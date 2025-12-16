//
//  CryptoRowView.swift
//  CryptoTracker
//
//  Рядок для відображення криптовалюти у списку
//

import SwiftUI

struct CryptoRowView: View {
    
    let coin: CryptoCoin
    let isInWatchlist: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            CryptoIconView(imageURL: coin.image)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(coin.name)
                    .font(.headline)
                    .foregroundColor(.primaryText)
                
                Text(coin.symbol.uppercased())
                    .font(.subheadline)
                    .foregroundColor(.secondaryText)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(coin.currentPrice.toCurrency())
                    .font(.headline)
                    .foregroundColor(.primaryText)
                
                HStack(spacing: 4) {
                    Image(systemName: coin.isPriceUp ? "arrow.up" : "arrow.down")
                        .font(.caption)
                    
                    Text(coin.priceChangePercentage24h?.toPercentage() ?? "N/A")
                        .font(.subheadline)
                }
                .foregroundColor(coin.isPriceUp ? .priceUp : .priceDown)
            }
            
            if isInWatchlist {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                    .font(.system(size: 16))
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.rowBackground)
        .cornerRadius(10)
    }
}

struct CryptoIconView: View {
    let imageURL: String?
    
    var body: some View {
        Group {
            if let urlString = imageURL, let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(width: Constants.UI.imageSize, height: Constants.UI.imageSize)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                    case .failure:
                        Image(systemName: "photo.circle.fill")
                            .resizable()
                            .scaledToFit()
                            .foregroundColor(.gray)
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(width: Constants.UI.imageSize, height: Constants.UI.imageSize)
                .clipShape(Circle())
            } else {
                Image(systemName: "bitcoinsign.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(.orange)
                    .frame(width: Constants.UI.imageSize, height: Constants.UI.imageSize)
            }
        }
    }
}

struct CryptoRowView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 10) {
            CryptoRowView(coin: CryptoCoin.example, isInWatchlist: false)
            CryptoRowView(coin: CryptoCoin.exampleDown, isInWatchlist: true)
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
