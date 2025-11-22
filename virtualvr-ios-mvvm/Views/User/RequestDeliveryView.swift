//
//  RequestDeliveryView.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 21/11/25.
//

import SwiftUI
import MapKit
import FirebaseAuth

struct RequestDeliveryView: View {
    @State private var viewModel = RequestDeliveryViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    pickupSection
                    deliverySection
                    itemDetailsSection
                    
                    if viewModel.estimatedCost > 0 {
                        costSummarySection
                    }
                    
                    requestButton
                }
                .padding()
            }
        }
        .navigationTitle("Solicitar Domicilio")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage)
        }
        .alert("¡Éxito!", isPresented: $viewModel.showSuccess) {
            Button("Ver mis solicitudes") {
                viewModel.showSuccess = false
                dismiss()
            }
            Button("Nueva solicitud") {
                viewModel.showSuccess = false
                viewModel.resetForm()
            }
        } message: {
            Text("Tu solicitud de domicilio ha sido creada exitosamente")
        }
    }
    
    // MARK: - Pickup Section
    
    private var pickupSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "location.circle.fill")
                    .foregroundColor(.green)
                Text("Punto de Recogida")
                    .font(.headline)
            }
            
            VStack(spacing: 12) {
                CustomTextField(
                    icon: "mappin.circle",
                    placeholder: "Dirección de recogida",
                    text: $viewModel.pickupAddress
                )
                .onChange(of: viewModel.pickupAddress) {
                    viewModel.calculateIfReady()
                }
                
                CustomTextField(
                    icon: "house",
                    placeholder: "Barrio",
                    text: $viewModel.pickupNeighborhood
                )
                
                CustomTextField(
                    icon: "person",
                    placeholder: "Nombre del remitente",
                    text: $viewModel.pickupContactName
                )
                
                CustomTextField(
                    icon: "phone",
                    placeholder: "Teléfono del remitente",
                    text: $viewModel.pickupPhone,
                    keyboardType: .phonePad
                )
                
                CustomTextField(
                    icon: "note.text",
                    placeholder: "Notas adicionales (opcional)",
                    text: $viewModel.pickupNotes
                )
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    // MARK: - Delivery Section
    
    private var deliverySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "location.circle.fill")
                    .foregroundColor(.red)
                Text("Punto de Entrega")
                    .font(.headline)
            }
            
            VStack(spacing: 12) {
                CustomTextField(
                    icon: "mappin.circle",
                    placeholder: "Dirección de entrega",
                    text: $viewModel.deliveryAddress
                )
                .onChange(of: viewModel.deliveryAddress) {
                    viewModel.calculateIfReady()
                }
                
                CustomTextField(
                    icon: "house",
                    placeholder: "Barrio",
                    text: $viewModel.deliveryNeighborhood
                )
                
                CustomTextField(
                    icon: "person",
                    placeholder: "Nombre del destinatario",
                    text: $viewModel.deliveryContactName
                )
                
                CustomTextField(
                    icon: "phone",
                    placeholder: "Teléfono del destinatario",
                    text: $viewModel.deliveryPhone,
                    keyboardType: .phonePad
                )
                
                CustomTextField(
                    icon: "note.text",
                    placeholder: "Notas adicionales (opcional)",
                    text: $viewModel.deliveryNotes
                )
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    // MARK: - Item Details Section
    
    private var itemDetailsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "shippingbox")
                    .foregroundColor(.blue)
                Text("Detalles del Envío")
                    .font(.headline)
            }
            
            VStack(spacing: 12) {
                CustomTextField(
                    icon: "text.bubble",
                    placeholder: "¿Qué vas a enviar?",
                    text: $viewModel.itemDescription
                )
                
                CustomTextField(
                    icon: "note.text",
                    placeholder: "Notas adicionales (opcional)",
                    text: $viewModel.additionalNotes
                )
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    // MARK: - Cost Summary
    
    private var costSummarySection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Resumen")
                    .font(.headline)
                Spacer()
                if viewModel.isPreferential {
                    Text("Cliente VIP")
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
                    Text(String(format: "%.2f km", viewModel.distance))
                        .fontWeight(.medium)
                }
                
                Divider()
                
                HStack {
                    Text("Costo estimado")
                        .font(.headline)
                    Spacer()
                    Text(viewModel.formattedCost)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }
            }
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - Request Button
    
    private var requestButton: some View {
        Button(action: {
            Task {
                await viewModel.createRequest()
            }
        }) {
            HStack {
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Image(systemName: "paperplane.fill")
                    Text("Solicitar Domicilio")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(viewModel.canSubmit ? Color.blue : Color.gray)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .disabled(!viewModel.canSubmit || viewModel.isLoading)
    }
}
    
#Preview {
    NavigationStack {
        RequestDeliveryView()
    }
}
