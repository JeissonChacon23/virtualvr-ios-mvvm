//
//  UserHomeView.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 16/11/25.
//

import SwiftUI
import FirebaseAuth

struct UserHomeView: View {
    @Environment(AuthService.self) private var authService
    @State private var userData: User?
    @State private var isLoading = true
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            if isLoading {
                ProgressView("Cargando...")
            } else if let user = userData {
                ScrollView {
                    VStack(spacing: 20) {
                        headerSection(user)
                        quickActionsSection
                        recentRequestsSection
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Inicio")
        .task {
            await loadUserData()
        }
    }
    
    // MARK: - Header Section
    
    private func headerSection(_ user: User) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "person.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("¡Hola, \(user.fullName)!")
                .font(.title2)
                .fontWeight(.bold)
            
            if user.isPreferential {
                HStack(spacing: 6) {
                    Image(systemName: "star.fill")
                    Text("Cliente VIP")
                }
                .font(.caption)
                .fontWeight(.semibold)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.purple.opacity(0.2))
                .foregroundColor(.purple)
                .clipShape(Capsule())
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    // MARK: - Quick Actions
    
    private var quickActionsSection: some View {
        VStack(spacing: 12) {
            Text("Acciones Rápidas")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 12) {
                NavigationLink(destination: RequestDeliveryView()) {
                    QuickActionCard(
                        icon: "bicycle",
                        title: "Solicitar Domicilio",
                        description: "Envía un paquete o documento",
                        color: .blue
                    )
                }
                
                NavigationLink(destination: UserRequestsView()) {
                    QuickActionCard(
                        icon: "list.bullet",
                        title: "Ver Mis Pedidos",
                        description: "Revisa el estado de tus envíos",
                        color: .green
                    )
                }
            }
        }
    }
    
    // MARK: - Recent Requests
    
    private var recentRequestsSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Pedidos Recientes")
                    .font(.headline)
                
                Spacer()
                
                NavigationLink(destination: UserRequestsView()) {
                    Text("Ver todos")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
            }
            
            Text("No hay pedidos recientes")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity)
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(12)
        }
    }
    
    // MARK: - Load Data
    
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

// MARK: - Quick Action Card

struct QuickActionCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(color)
                .frame(width: 60, height: 60)
                .background(color.opacity(0.1))
                .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
}

#Preview {
    NavigationStack {
        UserHomeView()
    }
    .environment(AuthService.shared)
}
