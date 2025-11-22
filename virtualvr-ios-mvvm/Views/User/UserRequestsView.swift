//
//  UserRequestsView.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 22/11/25.
//

import SwiftUI
import FirebaseAuth

struct UserRequestsView: View {
    @State private var viewModel = UserRequestsViewModel()
    @State private var selectedRequest: DeliveryRequest?
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Filter Tabs
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        FilterChip(
                            title: "Todas",
                            count: viewModel.requests.count,
                            isSelected: viewModel.selectedFilter == .all
                        ) {
                            viewModel.selectedFilter = .all
                        }
                        
                        FilterChip(
                            title: "Pendientes",
                            count: viewModel.pendingCount,
                            isSelected: viewModel.selectedFilter == .pending,
                            color: .orange
                        ) {
                            viewModel.selectedFilter = .pending
                        }
                        
                        FilterChip(
                            title: "Activas",
                            count: viewModel.activeCount,
                            isSelected: viewModel.selectedFilter == .active,
                            color: .blue
                        ) {
                            viewModel.selectedFilter = .active
                        }
                        
                        FilterChip(
                            title: "Completadas",
                            count: viewModel.completedCount,
                            isSelected: viewModel.selectedFilter == .completed,
                            color: .green
                        ) {
                            viewModel.selectedFilter = .completed
                        }
                        
                        FilterChip(
                            title: "Canceladas",
                            count: viewModel.cancelledCount,
                            isSelected: viewModel.selectedFilter == .cancelled,
                            color: .red
                        ) {
                            viewModel.selectedFilter = .cancelled
                        }
                    }
                    .padding()
                }
                .background(.ultraThinMaterial)
                
                // Content
                if viewModel.isLoading {
                    Spacer()
                    ProgressView("Cargando solicitudes...")
                    Spacer()
                } else if viewModel.filteredRequests.isEmpty {
                    emptyStateView
                } else {
                    requestsList
                }
            }
        }
        .navigationTitle("Mis Solicitudes")
        .task {
            await viewModel.loadRequests()
        }
        .refreshable {
            await viewModel.loadRequests()
        }
        .sheet(item: $selectedRequest) { request in
            NavigationStack {
                RequestDetailView(request: request)
            }
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage)
        }
    }
    
    // MARK: - Requests List
    
    private var requestsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.filteredRequests) { request in
                    RequestCard(request: request)
                        .onTapGesture {
                            selectedRequest = request
                        }
                }
            }
            .padding()
        }
    }
    
    // MARK: - Empty State
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: emptyStateIcon)
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text(emptyStateTitle)
                .font(.title2)
                .fontWeight(.semibold)
            
            Text(emptyStateMessage)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxHeight: .infinity)
    }
    
    private var emptyStateIcon: String {
        switch viewModel.selectedFilter {
        case .all: return "shippingbox"
        case .pending: return "clock"
        case .active: return "car"
        case .completed: return "checkmark.circle"
        case .cancelled: return "xmark.circle"
        }
    }
    
    private var emptyStateTitle: String {
        switch viewModel.selectedFilter {
        case .all: return "No hay solicitudes"
        case .pending: return "No hay solicitudes pendientes"
        case .active: return "No hay solicitudes activas"
        case .completed: return "No hay solicitudes completadas"
        case .cancelled: return "No hay solicitudes canceladas"
        }
    }
    
    private var emptyStateMessage: String {
        switch viewModel.selectedFilter {
        case .all: return "Aún no has realizado ninguna solicitud de domicilio"
        case .pending: return "No tienes solicitudes esperando ser aceptadas"
        case .active: return "No tienes solicitudes en proceso"
        case .completed: return "No has completado ninguna solicitud"
        case .cancelled: return "No tienes solicitudes canceladas"
        }
    }
}

// MARK: - Filter Chip

struct FilterChip: View {
    let title: String
    let count: Int
    let isSelected: Bool
    var color: Color = .blue
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .regular)
                
                Text("\(count)")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(isSelected ? Color.white.opacity(0.3) : Color.gray.opacity(0.2))
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(isSelected ? color : Color.gray.opacity(0.1))
            .foregroundColor(isSelected ? .white : .primary)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Request Card

struct RequestCard: View {
    let request: DeliveryRequest
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: request.status.icon)
                        .font(.caption)
                    Text(request.status.displayName)
                        .font(.caption)
                        .fontWeight(.semibold)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(statusColor.opacity(0.2))
                .foregroundColor(statusColor)
                .clipShape(Capsule())
                
                Spacer()
                
                Text(request.createdAt, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Route
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "location.circle.fill")
                        .foregroundColor(.green)
                        .font(.caption)
                    Text(request.pickupNeighborhood)
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                
                HStack(spacing: 8) {
                    Image(systemName: "arrow.down")
                        .foregroundColor(.gray)
                        .font(.caption2)
                    Text(request.formattedDistance)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.leading, 8)
                
                HStack(spacing: 8) {
                    Image(systemName: "location.circle.fill")
                        .foregroundColor(.red)
                        .font(.caption)
                    Text(request.deliveryNeighborhood)
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
            }
            
            Divider()
            
            // Footer
            HStack {
                HStack(spacing: 4) {
                    Image(systemName: "shippingbox")
                        .font(.caption)
                    Text(request.itemDescription)
                        .font(.caption)
                        .lineLimit(1)
                }
                .foregroundColor(.secondary)
                
                Spacer()
                
                Text(request.formattedCost)
                    .font(.headline)
                    .foregroundColor(.blue)
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    private var statusColor: Color {
        switch request.status {
        case .pending: return .orange
        case .accepted: return .blue
        case .pickedUp: return .purple
        case .inTransit: return .teal
        case .delivered, .completed: return .green
        case .cancelled: return .red
        }
    }
}

#Preview {
    NavigationStack {
        UserRequestsView()
    }
}
