//
//  RootView.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 16/11/25.
//

import SwiftUI
import FirebaseAuth

struct RootView: View {
    @State private var authService = AuthService.shared
    @State private var userType: UserType?
    @State private var isLoading = true
    
    var body: some View {
        Group {
            if isLoading {
                ProgressView("Cargando...")
            } else {
                if authService.isAuthenticated {
                    if let type = userType {
                        switch type {
                        case .user:
                            UserTabView()
                        case .delivery:
                            DeliveryTabView()
                        case .shop:
                            Text("Vista de Comercio - Por implementar")
                        }
                    } else {
                        ProgressView("Cargando tipo de usuario...")
                    }
                } else {
                    UserTypeSelectionView()
                }
            }
        }
        .environment(authService)
        .task {
            await checkUserType()
        }
        .onChange(of: authService.isAuthenticated) {
            Task {
                await checkUserType()
            }
        }
    }
    
    private func checkUserType() async {
        guard let uid = authService.currentUser?.uid else {
            isLoading = false
            userType = nil
            return
        }
        
        // Intentar obtener el usuario normal
        do {
            _ = try await FirestoreService.shared.getUser(uid: uid)
            userType = .user
            isLoading = false
            return
        } catch {
            print("No es usuario normal: \(error)")
        }
        
        // Intentar obtener el delivery
        do {
            _ = try await FirestoreService.shared.getDelivery(uid: uid)
            userType = .delivery
            isLoading = false
            return
        } catch {
            print("No es delivery: \(error)")
        }
        
        // Si no es ninguno, cerrar sesión
        try? authService.signOut()
        userType = nil
        isLoading = false
    }
}

#Preview {
    RootView()
}
