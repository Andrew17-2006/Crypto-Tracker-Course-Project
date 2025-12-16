//
//  Extensions.swift
//  CryptoTracker
//
//  Корисні розширення для форматування та UI
//

import SwiftUI

extension Double {
    func toCurrency() -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2
        return formatter.string(from: NSNumber(value: self)) ?? "$0.00"
    }
    
    func toPercentage() -> String {
        let sign = self >= 0 ? "+" : ""
        return String(format: "%@%.2f%%", sign, self)
    }
    
    func toAbbreviated() -> String {
        let billion = 1_000_000_000.0
        let million = 1_000_000.0
        let thousand = 1_000.0
        
        if self >= billion {
            return String(format: "$%.2fB", self / billion)
        } else if self >= million {
            return String(format: "$%.2fM", self / million)
        } else if self >= thousand {
            return String(format: "$%.2fK", self / thousand)
        } else {
            return String(format: "$%.2f", self)
        }
    }
}

extension Color {
    static let priceUp = Color.green
    
    static let priceDown = Color.red
    
    static let rowBackground = Color(UIColor.secondarySystemBackground)
    
    static let primaryText = Color.primary
    
    static let secondaryText = Color.secondary
    
    static let accent = Color.blue
}

extension View {
    func cardStyle() -> some View {
        self
            .padding()
            .background(Color.rowBackground)
            .cornerRadius(Constants.UI.cornerRadius)
            .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

extension String {
    func capitalizingFirstLetter() -> String {
        return prefix(1).uppercased() + dropFirst()
    }
}

extension Image {
    func cryptoIconStyle() -> some View {
        self
            .resizable()
            .scaledToFit()
            .frame(width: Constants.UI.imageSize, height: Constants.UI.imageSize)
            .clipShape(Circle())
    }
    

    func avatarStyle() -> some View {
        self
            .resizable()
            .scaledToFill()
            .frame(width: Constants.UI.avatarSize, height: Constants.UI.avatarSize)
            .clipShape(Circle())
            .overlay(Circle().stroke(Color.accent, lineWidth: 3))
    }
}
