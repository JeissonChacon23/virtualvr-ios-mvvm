//
//  DeliveryTabView.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 22/11/25.
//

import SwiftUI
import FirebaseAuth

struct DeliveryTabView: View {
    @Environment(AuthService.self) private var authService
    @State private var deliveryData: Delivery?
    @State private var isLoading = true
    
    var body: some View {
        Group {
            if isLoading {
                ProgressView("Cargando...")
            } else {
                TabView {
                    Tab("Inicio", systemImage: "house.fill") {
                        NavigationStack {
                            DeliveryHomeView()
                        }
                    }
                    
                    Tab("Pedidos", systemImage: "list.bullet") {
                        NavigationStack {
                            Text("Pedidos")
                                .navigationTitle("Pedidos")
                        }
                    }
                    
                    Tab("Perfil", systemImage: "person.fill") {
                        NavigationStack {
                            DeliveryProfileView(deliveryData: deliveryData)
                        }
                    }
                }
            }
        }
        .task {
            await loadDeliveryData()
        }
    }
    
    private func loadDeliveryData() async {
        guard let uid = authService.currentUser?.uid else { return }
        
        do {
            deliveryData = try await FirestoreService.shared.getDelivery(uid: uid)
            isLoading = false
        } catch {
            print("Error loading delivery data: \(error)")
            isLoading = false
        }
    }
}

#Preview {
    DeliveryTabView()
        .environment(AuthService.shared)
}
