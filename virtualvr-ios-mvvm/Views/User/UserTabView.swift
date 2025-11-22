//
//  UserTabView.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 17/11/25.
//

import SwiftUI
import FirebaseAuth

struct UserTabView: View {
    @Environment(AuthService.self) private var authService
    @State private var userData: User?
    @State private var isLoading = true
    
    var body: some View {
        Group {
            if isLoading {
                ProgressView("Cargando...")
            } else {
                TabView {
                    Tab("Inicio", systemImage: "house.fill") {
                        NavigationStack {
                            UserHomeView()
                        }
                    }
                    
                    Tab("Domicilio", systemImage: "bicycle") {
                        NavigationStack {
                            RequestDeliveryView()
                        }
                    }
                    
                    Tab("Pedidos", systemImage: "list.bullet") {
                        NavigationStack {
                            UserRequestsView()
                        }
                    }
                    
                    Tab("Perfil", systemImage: "person.fill") {
                        NavigationStack {
                            UserProfileView(userData: userData)
                        }
                    }
                }
            }
        }
        .task {
            await loadUserData()
        }
    }
    
    private func loadUserData() async {
        guard let uid = authService.currentUser?.uid else { return }
        
        do {
            userData = try await FirestoreService.shared.getUser(uid: uid)
            isLoading = false
        } catch {
            print("Error loading user data: \(error)")
            isLoading = false
        }
    }
}

#Preview {
    UserTabView()
        .environment(AuthService.shared)
}
