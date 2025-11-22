//
//  DeliveryProfileView.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 22/11/25.
//

import SwiftUI

struct DeliveryProfileView: View {
    let deliveryData: Delivery?
    @Environment(AuthService.self) private var authService
    @State private var showEditProfile = false
    @State private var showLogoutAlert = false
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    profileHeader
                    
                    // ✅ CORRECCIÓN: usar guard para evitar advertencia
                    if let delivery = deliveryData {
                        if !delivery.isProfileComplete {
                            incompleteProfileBanner(delivery: delivery)
                        }
                        
                        if !delivery.isApproved {
                            pendingApprovalBanner(delivery: delivery)
                        }
                        
                        statsSection(delivery)
                        personalInfoSection(delivery)
                        vehicleSection(delivery)
                        workPreferencesSection(delivery)
                    }
                    
                    logoutButton
                }
                .padding()
            }
        }
        .navigationTitle("Mi Perfil")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if deliveryData != nil {
                    Button {
                        showEditProfile = true
                    } label: {
                        Image(systemName: "pencil.circle.fill")
                    }
                }
            }
        }
        .sheet(isPresented: $showEditProfile) {
            if let delivery = deliveryData {
                EditDeliveryProfileView(delivery: delivery)
            }
        }
        .alert("Cerrar Sesión", isPresented: $showLogoutAlert) {
            Button("Cancelar", role: .cancel) {}
            Button("Cerrar Sesión", role: .destructive) {
                signOut()
            }
        } message: {
            Text("¿Estás seguro de que deseas cerrar sesión?")
        }
    }
    
    // MARK: - Profile Header
    
    private var profileHeader: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.green)
            
            if let delivery = deliveryData {
                Text(delivery.fullName)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(delivery.email)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 6) {
                    Circle()
                        .fill(statusColor(delivery.status))
                        .frame(width: 8, height: 8)
                    Text(delivery.status.displayName)
                        .font(.caption)
                        .fontWeight(.semibold)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(statusColor(delivery.status).opacity(0.2))
                .foregroundColor(statusColor(delivery.status))
                .clipShape(Capsule())
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    private func statusColor(_ status: DeliveryStatus) -> Color {
        switch status {
        case .available: return .green
        case .busy: return .orange
        case .offline: return .gray
        }
    }
    
    // MARK: - Incomplete Profile Banner
    
    private func incompleteProfileBanner(delivery: Delivery) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.orange)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Perfil Incompleto")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text("Completa tu perfil para empezar a recibir pedidos")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button {
                showEditProfile = true
            } label: {
                Text("Completar")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .clipShape(Capsule())
            }
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - Pending Approval Banner
    
    private func pendingApprovalBanner(delivery: Delivery) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "clock.fill")
                .foregroundColor(.blue)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Aprobación Pendiente")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text("Tu cuenta está siendo revisada por el administrador")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - Stats Section
    
    private func statsSection(_ delivery: Delivery) -> some View {
        HStack(spacing: 12) {
            StatCard(
                icon: "checkmark.circle.fill",
                value: "\(delivery.totalDeliveries)",
                label: "Entregas",
                color: .blue
            )
            
            StatCard(
                icon: "star.fill",
                value: String(format: "%.1f", delivery.rating),
                label: "Calificación",
                color: .yellow
            )
            
            StatCard(
                icon: "dollarsign.circle.fill",
                value: "$\(Int(delivery.totalEarnings))",
                label: "Ganancias",
                color: .green
            )
        }
    }
    
    // MARK: - Personal Info Section
    
    private func personalInfoSection(_ delivery: Delivery) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Información Personal")
                .font(.headline)
            
            InfoRow(icon: "person", label: "Nombre", value: delivery.fullName)
            InfoRow(icon: "creditcard", label: "Cédula", value: delivery.idCard)
            InfoRow(icon: "phone", label: "Teléfono", value: delivery.phone)
            InfoRow(icon: "location", label: "Dirección", value: delivery.address)
            InfoRow(icon: "house", label: "Barrio", value: delivery.neighborhood)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    // MARK: - Vehicle Section
    
    private func vehicleSection(_ delivery: Delivery) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Vehículo")
                .font(.headline)
            
            InfoRow(icon: "car", label: "Tipo", value: delivery.vehicleType.displayName)
            InfoRow(icon: "number.square", label: "Placa", value: delivery.vehiclePlate)
            InfoRow(icon: "rectangle.3.group", label: "Marca", value: delivery.vehicleBrand)
            InfoRow(icon: "car.2", label: "Modelo", value: delivery.vehicleModel)
            InfoRow(icon: "paintpalette", label: "Color", value: delivery.vehicleColor)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    // MARK: - Work Preferences Section
    
    private func workPreferencesSection(_ delivery: Delivery) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Preferencias de Trabajo")
                .font(.headline)
            
            PreferenceRow(
                icon: "envelope.fill",
                label: "Mensajería",
                isEnabled: delivery.acceptsMessaging
            )
            
            PreferenceRow(
                icon: "basket.fill",
                label: "Mandados",
                isEnabled: delivery.acceptsErrands
            )
            
            PreferenceRow(
                icon: "person.2.fill",
                label: "Transporte",
                isEnabled: delivery.acceptsTransport
            )
            
            InfoRow(
                icon: "map",
                label: "Distancia máxima",
                value: "\(Int(delivery.maxDeliveryDistance)) km"
            )
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    // MARK: - Logout Button
    
    private var logoutButton: some View {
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
            .background(Color.red)
            .foregroundColor(.white)
            .cornerRadius(12)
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
}

// MARK: - Stat Card

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
}

// MARK: - Preference Row

struct PreferenceRow: View {
    let icon: String
    let label: String
    let isEnabled: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.secondary)
                .frame(width: 24)
            
            Text(label)
                .font(.subheadline)
            
            Spacer()
            
            Image(systemName: isEnabled ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundColor(isEnabled ? .green : .red)
        }
    }
}

#Preview {
    NavigationStack {
        DeliveryProfileView(deliveryData: Delivery())
    }
    .environment(AuthService.shared)
}
