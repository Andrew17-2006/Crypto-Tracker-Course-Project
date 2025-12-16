//
//  ProfileView.swift
//  CryptoTracker
//
//  Екран профілю користувача з аватаром
//

import SwiftUI

struct ProfileView: View {
    
    @StateObject private var viewModel = ProfileViewModel()
    @State private var showImagePicker = false
    @State private var showActionSheet = false
    @State private var showNameAlert = false
    @State private var newUserName = ""
    @Binding var selectedTab: Int
    @AppStorage("isDarkMode") private var isDarkMode = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 30) {
                    VStack(spacing: 15) {
                        Button {
                            showActionSheet = true
                        } label: {
                            if let avatar = viewModel.userAvatar {
                                Image(uiImage: avatar)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: Constants.UI.avatarSize, height: Constants.UI.avatarSize)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(Color.accent, lineWidth: 3))
                                    .shadow(radius: 5)
                            } else {
                                ZStack {
                                    Circle()
                                        .fill(Color.gray.opacity(0.3))
                                        .frame(width: Constants.UI.avatarSize, height: Constants.UI.avatarSize)
                                    
                                    Image(systemName: "person.circle.fill")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: Constants.UI.avatarSize, height: Constants.UI.avatarSize)
                                        .foregroundColor(.gray)
                                }
                                .overlay(Circle().stroke(Color.accent, lineWidth: 3))
                            }
                        }
                        .overlay(alignment: .bottomTrailing) {
                            Circle()
                                .fill(Color.accent)
                                .frame(width: 36, height: 36)
                                .overlay {
                                    Image(systemName: "camera.fill")
                                        .foregroundColor(.white)
                                        .font(.system(size: 16))
                                }
                                .offset(x: -5, y: -5)
                        }
                        
                        Text(viewModel.userName)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Button("Змінити ім'я") {
                            newUserName = viewModel.userName
                            showNameAlert = true
                        }
                        .font(.subheadline)
                        .foregroundColor(.accent)
                    }
                    .padding(.top, 20)
                    
                    VStack(spacing: 15) {
                        Toggle(isOn: $isDarkMode) {
                            HStack(spacing: 15) {
                                ZStack {
                                    Circle()
                                        .fill(Color.purple.opacity(0.2))
                                        .frame(width: 50, height: 50)
                                    
                                    Image(systemName: isDarkMode ? "moon.fill" : "sun.max.fill")
                                        .font(.system(size: 24))
                                        .foregroundColor(.purple)
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Тема")
                                        .font(.headline)
                                        .foregroundColor(.primaryText)
                                    
                                    Text(isDarkMode ? "Темна" : "Світла")
                                        .font(.subheadline)
                                        .foregroundColor(.secondaryText)
                                }
                                
                                Spacer()
                            }
                        }
                        .toggleStyle(SwitchToggleStyle(tint: .purple))
                        .padding()
                        .background(Color.rowBackground)
                        .cornerRadius(12)
                        
                        Button {
                            selectedTab = 1
                        } label: {
                            ProfileInfoCard(
                                icon: "star.fill",
                                title: "Моніторинг",
                                subtitle: "\(viewModel.watchlistCount) обраних",
                                color: .yellow
                            )
                        }
                        
                        NavigationLink(destination: TrackingView()) {
                            ProfileInfoCard(
                                icon: "chart.line.uptrend.xyaxis",
                                title: "Трекінг",
                                subtitle: "Статистика та аналітика",
                                color: .green
                            )
                        }
                    }
                    .padding(.horizontal)
                    
                    if viewModel.userAvatar != nil {
                        Button(role: .destructive) {
                            viewModel.removeAvatar()
                        } label: {
                            Label("Видалити аватар", systemImage: "trash")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red.opacity(0.1))
                                .foregroundColor(.red)
                                .cornerRadius(10)
                        }
                        .padding(.horizontal)
                    }
                    
                    Spacer()
                }
            }
            .navigationTitle("Профіль")
            .preferredColorScheme(isDarkMode ? .dark : .light) // Застосування теми
            .confirmationDialog("Вибрати фото", isPresented: $showActionSheet, titleVisibility: .visible) {
                Button("Фотогалерея") {
                    showImagePicker = true
                }
                Button("Скасувати", role: .cancel) { }
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(selectedImage: $viewModel.selectedImage)
            }
            .alert("Змінити ім'я", isPresented: $showNameAlert) {
                TextField("Введіть ім'я", text: $newUserName)
                Button("Скасувати", role: .cancel) { }
                Button("Зберегти") {
                    viewModel.saveUserName(newUserName)
                }
            } message: {
                Text("Введіть нове ім'я користувача")
            }
        }
    }
}

struct ProfileInfoCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primaryText)
                
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondaryText)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
                .font(.system(size: 14))
        }
        .padding()
        .background(Color.rowBackground)
        .cornerRadius(12)
    }
}

@MainActor
class ProfileViewModel: ObservableObject {
    
    @Published var userAvatar: UIImage?
    @Published var userName: String = "Користувач"
    @Published var selectedImage: UIImage? {
        didSet {
            if let image = selectedImage {
                saveAvatar(image)
            }
        }
    }
    @Published var watchlistCount: Int = 0
    
    private let storageService = LocalStorageService.shared
    
    init() {
        loadUserData()
        loadWatchlistCount()
    }
    
    private func loadUserData() {
        userAvatar = storageService.getUserAvatar()
        userName = storageService.getUserName() ?? "Користувач"
    }
    
    private func loadWatchlistCount() {
        watchlistCount = storageService.getWatchlist().count
    }
    
    private func saveAvatar(_ image: UIImage) {
        storageService.saveUserAvatar(image)
        userAvatar = image
    }
    
    func removeAvatar() {
        storageService.removeUserAvatar()
        userAvatar = nil
    }
    
    func saveUserName(_ name: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedName.isEmpty {
            storageService.saveUserName(trimmedName)
            userName = trimmedName
        }
    }
}
