//
//  RequestDetailView.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 22/11/25.
//

import SwiftUI
import MapKit

struct RequestDetailView: View {
    let request: DeliveryRequest
    @Environment(\.dismiss) var dismiss
    @State private var showCancelAlert = false
    @State private var isCancelling = false
    @State private var cameraPosition: MapCameraPosition
    
    init(request: DeliveryRequest) {
        self.request = request
        
        let centerLat = (request.pickupLatitude + request.deliveryLatitude) / 2
        let centerLon = (request.pickupLongitude + request.deliveryLongitude) / 2
        
        _cameraPosition = State(initialValue: .region(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: centerLat, longitude: centerLon),
            span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
        )))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                statusSection
                mapSection
                routeSection
                itemSection
                
                if request.deliveryPersonName != nil {
                    deliveryPersonSection
                }
                
                costSection
                timelineSection
                
                if request.status == .pending {
                    cancelButton
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Detalle de Solicitud")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Cerrar") {
                    dismiss()
                }
            }
        }
        .alert("Cancelar Solicitud", isPresented: $showCancelAlert) {
            Button("No", role: .cancel) {}
            Button("Sí, cancelar", role: .destructive) {
                Task {
                    await cancelRequest()
                }
            }
        } message: {
            Text("¿Estás seguro de que deseas cancelar esta solicitud?")
        }
    }
    
    // MARK: - Status Section
    
    private var statusSection: some View {
        VStack(spacing: 12) {
            Image(systemName: request.status.icon)
                .font(.system(size: 50))
                .foregroundColor(statusColor)
            
            Text(request.status.displayName)
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Solicitud #\(request.id?.suffix(6).uppercased() ?? "------")")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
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
    
    // MARK: - Map Section
    
    private var mapSection: some View {
        Map(position: $cameraPosition) {
            Annotation("Recogida", coordinate: CLLocationCoordinate2D(
                latitude: request.pickupLatitude,
                longitude: request.pickupLongitude
            )) {
                ZStack {
                    Circle()
                        .fill(.green)
                        .frame(width: 30, height: 30)
                    Image(systemName: "mappin.circle.fill")
                        .foregroundStyle(.white)
                }
            }
            
            Annotation("Entrega", coordinate: CLLocationCoordinate2D(
                latitude: request.deliveryLatitude,
                longitude: request.deliveryLongitude
            )) {
                ZStack {
                    Circle()
                        .fill(.red)
                        .frame(width: 30, height: 30)
                    Image(systemName: "mappin.circle.fill")
                        .foregroundStyle(.white)
                }
            }
        }
        .mapStyle(.standard(elevation: .realistic))
        .mapControls {
            MapUserLocationButton()
            MapCompass()
        }
        .frame(height: 200)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    // MARK: - Route Section
    
    private var routeSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Ruta")
                .font(.headline)
            
            // Pickup
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "location.circle.fill")
                        .foregroundColor(.green)
                    Text("Recogida")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(request.pickupAddress)
                        .font(.subheadline)
                    Text(request.pickupNeighborhood)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    HStack {
                        Image(systemName: "person")
                            .font(.caption)
                        Text(request.pickupContactName)
                            .font(.caption)
                        
                        Image(systemName: "phone")
                            .font(.caption)
                        Text(request.pickupPhone)
                            .font(.caption)
                    }
                    .foregroundColor(.secondary)
                    
                    if let notes = request.pickupNotes {
                        Text("Nota: \(notes)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .italic()
                    }
                }
                .padding(.leading, 28)
            }
            
            Divider()
            
            // Delivery
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "location.circle.fill")
                        .foregroundColor(.red)
                    Text("Entrega")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(request.deliveryAddress)
                        .font(.subheadline)
                    Text(request.deliveryNeighborhood)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    HStack {
                        Image(systemName: "person")
                            .font(.caption)
                        Text(request.deliveryContactName)
                            .font(.caption)
                        
                        Image(systemName: "phone")
                            .font(.caption)
                        Text(request.deliveryPhone)
                            .font(.caption)
                    }
                    .foregroundColor(.secondary)
                    
                    if let notes = request.deliveryNotes {
                        Text("Nota: \(notes)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .italic()
                    }
                }
                .padding(.leading, 28)
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    // MARK: - Item Section
    
    private var itemSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("¿Qué se envía?")
                .font(.headline)
            
            HStack(spacing: 8) {
                Image(systemName: "shippingbox.fill")
                    .foregroundColor(.blue)
                Text(request.itemDescription)
                    .font(.subheadline)
            }
            
            if let notes = request.additionalNotes {
                Text("Notas adicionales: \(notes)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    // MARK: - Delivery Person Section
    
    private var deliveryPersonSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Domiciliario")
                .font(.headline)
            
            HStack(spacing: 12) {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.blue)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(request.deliveryPersonName ?? "")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    
                    if let phone = request.deliveryPersonPhone {
                        Text(phone)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                if let phone = request.deliveryPersonPhone {
                    Button(action: {
                        if let url = URL(string: "tel://\(phone)") {
                            UIApplication.shared.open(url)
                        }
                    }) {
                        Image(systemName: "phone.fill")
                            .font(.title3)
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Color.green)
                            .clipShape(Circle())
                    }
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    // MARK: - Cost Section
    
    private var costSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Resumen")
                    .font(.headline)
                Spacer()
                if request.isPreferentialRate {
                    Text("Tarifa VIP")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.purple.opacity(0.2))
                        .foregroundColor(.purple)
                        .cornerRadius(8)
                }
            }
            
            VStack(spacing: 8) {
                HStack {
                    Text("Distancia")
                    Spacer()
                    Text(request.formattedDistance)
                        .fontWeight(.medium)
                }
                
                Divider()
                
                HStack {
                    Text("Costo")
                        .font(.headline)
                    Spacer()
                    Text(request.formattedCost)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }
                
                HStack {
                    Image(systemName: request.paymentMethod == .cash ? "banknote" : "creditcard")
                        .font(.caption)
                    Text(request.paymentMethod.displayName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    // MARK: - Timeline Section
    
    private var timelineSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Historial")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                TimelineItem(
                    icon: "clock",
                    title: "Solicitud creada",
                    date: request.createdAt,
                    isCompleted: true
                )
                
                if let acceptedAt = request.acceptedAt {
                    TimelineItem(
                        icon: "checkmark.circle",
                        title: "Aceptada",
                        date: acceptedAt,
                        isCompleted: true
                    )
                }
                
                if let pickedUpAt = request.pickedUpAt {
                    TimelineItem(
                        icon: "shippingbox",
                        title: "Recogida",
                        date: pickedUpAt,
                        isCompleted: true
                    )
                }
                
                if let inTransitAt = request.inTransitAt {
                    TimelineItem(
                        icon: "car",
                        title: "En camino",
                        date: inTransitAt,
                        isCompleted: true
                    )
                }
                
                if let deliveredAt = request.deliveredAt {
                    TimelineItem(
                        icon: "checkmark.seal",
                        title: "Entregada",
                        date: deliveredAt,
                        isCompleted: true
                    )
                }
                
                if let completedAt = request.completedAt {
                    TimelineItem(
                        icon: "checkmark.circle.fill",
                        title: "Completada",
                        date: completedAt,
                        isCompleted: true
                    )
                }
                
                if let cancelledAt = request.cancelledAt {
                    TimelineItem(
                        icon: "xmark.circle",
                        title: "Cancelada",
                        date: cancelledAt,
                        isCompleted: true
                    )
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    // MARK: - Cancel Button
    
    private var cancelButton: some View {
        Button(action: {
            showCancelAlert = true
        }) {
            HStack {
                if isCancelling {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Image(systemName: "xmark.circle")
                    Text("Cancelar Solicitud")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.red)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .disabled(isCancelling)
    }
    
    // MARK: - Cancel Request
    
    private func cancelRequest() async {
        guard let requestId = request.id else { return }
        
        isCancelling = true
        
        do {
            try await DeliveryRequestService.shared.cancelRequest(requestId: requestId)
            dismiss()
        } catch {
            print("Error al cancelar: \(error)")
        }
        
        isCancelling = false
    }
}

// MARK: - Timeline Item

struct TimelineItem: View {
    let icon: String
    let title: String
    let date: Date
    let isCompleted: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(isCompleted ? .blue : .gray)
                .font(.caption)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(isCompleted ? .semibold : .regular)
                
                Text("\(date.formatted(date: .abbreviated, time: .omitted)) \(date.formatted(date: .omitted, time: .shortened))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if isCompleted {
                Image(systemName: "checkmark")
                    .foregroundColor(.green)
                    .font(.caption)
            }
        }
    }
}

#Preview {
    NavigationStack {
        RequestDetailView(request: DeliveryRequest())
    }
}
