//
//  DeliveryHomeView.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 16/11/25.
//

import SwiftUI
import FirebaseAuth

struct DeliveryHomeView: View {
    @Environment(AuthService.self) private var authService
    @State private var deliveryData: Delivery?
    @State private var isLoading = true
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            if isLoading {
                ProgressView("Cargando...")
            } else if let delivery = deliveryData {
                ScrollView {
                    VStack(spacing: 20) {
                        headerSection(delivery)
                        statusCard(delivery)
                        statsSection(delivery)
                        quickActionsSection
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Inicio")
        .task {
            await loadDeliveryData()
        }
    }
    
    // MARK: - Header Section
    
    private func headerSection(_ delivery: Delivery) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "person.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.green)
            
            Text("¡Hola, \(delivery.firstName)!")
                .font(.title2)
                .fontWeight(.bold)
            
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
    
    // MARK: - Status Card
    
    private func statusCard(_ delivery: Delivery) -> some View {
        VStack(spacing: 12) {
            if !delivery.isProfileComplete {
                HStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Perfil Incompleto")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        
                        Text("Completa tu perfil para comenzar")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                .padding()
                .background(Color.orange.opacity(0.1))
                .cornerRadius(12)
            }
            
            if !delivery.isApproved {
                HStack(spacing: 12) {
                    Image(systemName: "clock.fill")
                        .foregroundColor(.blue)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Aprobación Pendiente")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        
                        Text("Tu cuenta está siendo revisada")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
            }
        }
    }
    
    // MARK: - Stats Section
    
    private func statsSection(_ delivery: Delivery) -> some View {
        VStack(spacing: 12) {
            Text("Estadísticas")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 12) {
                DeliveryStatCard(
                    icon: "checkmark.circle.fill",
                    value: "\(delivery.totalDeliveries)",
                    label: "Entregas",
                    color: .blue
                )
                
                DeliveryStatCard(
                    icon: "star.fill",
                    value: String(format: "%.1f", delivery.rating),
                    label: "Rating",
                    color: .yellow
                )
                
                DeliveryStatCard(
                    icon: "dollarsign.circle.fill",
                    value: "$\(Int(delivery.totalEarnings))",
                    label: "Ganancias",
                    color: .green
                )
            }
        }
    }
    
    // MARK: - Quick Actions
    
    private var quickActionsSection: some View {
        VStack(spacing: 12) {
            Text("Acciones Rápidas")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 12) {
                QuickActionButton(
                    icon: "location.fill",
                    title: "Ver Pedidos Disponibles",
                    color: .blue
                ) {
                    // Acción
                }
                
                QuickActionButton(
                    icon: "list.bullet",
                    title: "Mis Entregas",
                    color: .green
                ) {
                    // Acción
                }
                
                QuickActionButton(
                    icon: "chart.bar.fill",
                    title: "Ver Estadísticas",
                    color: .purple
                ) {
                    // Acción
                }
            }
        }
    }
    
    // MARK: - Load Data
    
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

// MARK: - Delivery Stat Card

struct DeliveryStatCard: View {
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

// MARK: - Quick Action Button

struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                    .frame(width: 40, height: 40)
                    .background(color.opacity(0.1))
                    .cornerRadius(8)
                
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(.ultraThinMaterial)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        DeliveryHomeView()
    }
    .environment(AuthService.shared)
}
