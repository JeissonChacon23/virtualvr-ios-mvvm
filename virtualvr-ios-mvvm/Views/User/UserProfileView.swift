//
//  UserProfileView.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 22/11/25.
//

import SwiftUI
import FirebaseAuth

struct UserProfileView: View {
    let userData: User?
    @Environment(AuthService.self) private var authService
    @State private var showLogoutAlert = false
    @State private var showDeleteAlert = false
    @State private var isDeleting = false
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    profileHeader
                    
                    if let user = userData {
                        personalInfoSection(user)
                        addressSection(user)
                        accountInfoSection(user)
                    }
                    
                    dangerZoneSection
                }
                .padding()
            }
        }
        .navigationTitle("Mi Perfil")
        .alert("Cerrar Sesión", isPresented: $showLogoutAlert) {
            Button("Cancelar", role: .cancel) {}
            Button("Cerrar Sesión", role: .destructive) {
                signOut()
            }
        } message: {
            Text("¿Estás seguro de que deseas cerrar sesión?")
        }
        .alert("Eliminar Cuenta", isPresented: $showDeleteAlert) {
            Button("Cancelar", role: .cancel) {}
            Button("Eliminar", role: .destructive) {
                Task {
                    await deleteAccount()
                }
            }
        } message: {
            Text("¿Estás seguro? Esta acción no se puede deshacer.")
        }
    }
    
    // MARK: - Profile Header
    
    private var profileHeader: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.blue)
            
            if let user = userData {
                Text(user.displayName)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(user.email)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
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
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    // MARK: - Personal Info Section
    
    private func personalInfoSection(_ user: User) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Información Personal")
                .font(.headline)
            
            InfoRow(icon: "person", label: "Nombre", value: user.fullName)
            InfoRow(icon: "person", label: "Apellido", value: user.lastName)
            InfoRow(icon: "creditcard", label: "Cédula", value: user.idCard)
            InfoRow(icon: "phone", label: "Teléfono", value: user.phone)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    // MARK: - Address Section
    
    private func addressSection(_ user: User) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Dirección")
                .font(.headline)
            
            InfoRow(icon: "location", label: "Dirección", value: user.address)
            InfoRow(icon: "house", label: "Barrio", value: user.neighborhood)
            InfoRow(icon: "building.2", label: "Ciudad", value: user.city)
            InfoRow(icon: "map", label: "Departamento", value: user.state)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    // MARK: - Account Info Section
    
    private func accountInfoSection(_ user: User) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Cuenta")
                .font(.headline)
            
            InfoRow(icon: "envelope", label: "Correo", value: user.email)
            InfoRow(icon: "calendar", label: "Miembro desde", value: user.registerDate.formatted(date: .long, time: .omitted))
            InfoRow(
                icon: user.isActive ? "checkmark.circle.fill" : "xmark.circle.fill",
                label: "Estado",
                value: user.isActive ? "Activa" : "Inactiva",
                valueColor: user.isActive ? .green : .red
            )
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    // MARK: - Danger Zone
    
    private var dangerZoneSection: some View {
        VStack(spacing: 12) {
            Button(action: {
                showLogoutAlert = true
            }) {
                HStack {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                    Text("Cerrar Sesión")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.orange)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            
            Button(action: {
                showDeleteAlert = true
            }) {
                HStack {
                    if isDeleting {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Image(systemName: "trash")
                        Text("Eliminar Cuenta")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.red)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(isDeleting)
        }
    }
    
    // MARK: - Actions
    
    private func signOut() {
        do {
            try authService.signOut()
        } catch {
            print("Error al cerrar sesión: \(error)")
        }
    }
    
    private func deleteAccount() async {
        isDeleting = true
        
        do {
            try await authService.deleteAccount()
        } catch {
            print("Error al eliminar cuenta: \(error)")
        }
        
        isDeleting = false
    }
}

// MARK: - Info Row

struct InfoRow: View {
    let icon: String
    let label: String
    let value: String
    var valueColor: Color = .primary
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.secondary)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.subheadline)
                    .foregroundColor(valueColor)
            }
            
            Spacer()
        }
    }
}

#Preview {
    NavigationStack {
        UserProfileView(userData: User())
    }
    .environment(AuthService.shared)
}
