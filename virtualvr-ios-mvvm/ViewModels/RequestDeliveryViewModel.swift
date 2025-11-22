//
//  RequestDeliveryViewModel.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 22/11/25.
//

import Foundation
import MapKit
import FirebaseAuth
import Observation

@MainActor
@Observable
class RequestDeliveryViewModel {
    // Pickup
    var pickupAddress = ""
    var pickupNeighborhood = ""
    var pickupContactName = ""
    var pickupPhone = ""
    var pickupNotes = ""
    
    // Delivery
    var deliveryAddress = ""
    var deliveryNeighborhood = ""
    var deliveryContactName = ""
    var deliveryPhone = ""
    var deliveryNotes = ""
    
    // Item
    var itemDescription = ""
    var additionalNotes = ""
    
    // Calculation
    var distance: Double = 0
    var estimatedCost: Double = 0
    var isPreferential = false
    var rateTableId: String?
    
    // UI State
    var isLoading = false
    var showError = false
    var errorMessage = ""
    var showSuccess = false
    
    var canSubmit: Bool {
        return !pickupAddress.isEmpty &&
               !pickupNeighborhood.isEmpty &&
               !pickupContactName.isEmpty &&
               !pickupPhone.isEmpty &&
               !deliveryAddress.isEmpty &&
               !deliveryNeighborhood.isEmpty &&
               !deliveryContactName.isEmpty &&
               !deliveryPhone.isEmpty &&
               !itemDescription.isEmpty &&
               estimatedCost > 0 &&
               !isLoading
    }
    
    var formattedCost: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "COP"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: estimatedCost)) ?? "$\(Int(estimatedCost))"
    }
    
    func calculateIfReady() {
        guard !pickupAddress.isEmpty && !deliveryAddress.isEmpty else {
            return
        }
        
        Task {
            await calculateCost()
        }
    }
    
    func calculateCost() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        // Simular coordenadas para Cúcuta
        let pickupCoordinate = CLLocationCoordinate2D(
            latitude: 7.89391 + Double.random(in: -0.02...0.02),
            longitude: -72.50782 + Double.random(in: -0.02...0.02)
        )
        
        let deliveryCoordinate = CLLocationCoordinate2D(
            latitude: 7.89391 + Double.random(in: -0.02...0.02),
            longitude: -72.50782 + Double.random(in: -0.02...0.02)
        )
        
        // Calcular distancia
        distance = RateCalculationService.shared.calculateDistance(
            from: pickupCoordinate,
            to: deliveryCoordinate
        )
        
        // Calcular costo
        do {
            let result = try await RateCalculationService.shared.calculateCost(
                distance: distance,
                userId: userId
            )
            
            estimatedCost = result.cost
            rateTableId = result.rateTableId
            isPreferential = result.isPreferential
            
        } catch {
            print("❌ Error al calcular costo: \(error)")
            errorMessage = "Error al calcular el costo"
            showError = true
        }
    }
    
    func createRequest() async {
        guard let userId = Auth.auth().currentUser?.uid,
              let userEmail = Auth.auth().currentUser?.email else {
            errorMessage = "No se pudo obtener la información del usuario"
            showError = true
            return
        }
        
        isLoading = true
        
        do {
            // Obtener datos del usuario
            let userData = try await FirestoreService.shared.getUser(uid: userId)
            
            // Generar coordenadas para guardar en la solicitud
            let pickupCoordinate = CLLocationCoordinate2D(
                latitude: 7.89391 + Double.random(in: -0.02...0.02),
                longitude: -72.50782 + Double.random(in: -0.02...0.02)
            )
            
            let deliveryCoordinate = CLLocationCoordinate2D(
                latitude: 7.89391 + Double.random(in: -0.02...0.02),
                longitude: -72.50782 + Double.random(in: -0.02...0.02)
            )
            
            // Crear solicitud
            var request = DeliveryRequest()
            request.clientId = userId
            request.clientName = userData.displayName
            request.clientPhone = userData.phone
            request.clientEmail = userEmail
            
            // Pickup
            request.pickupAddress = pickupAddress
            request.pickupNeighborhood = pickupNeighborhood
            request.pickupLatitude = pickupCoordinate.latitude
            request.pickupLongitude = pickupCoordinate.longitude
            request.pickupPhone = pickupPhone
            request.pickupContactName = pickupContactName
            request.pickupNotes = pickupNotes.isEmpty ? nil : pickupNotes
            
            // Delivery
            request.deliveryAddress = deliveryAddress
            request.deliveryNeighborhood = deliveryNeighborhood
            request.deliveryLatitude = deliveryCoordinate.latitude
            request.deliveryLongitude = deliveryCoordinate.longitude
            request.deliveryPhone = deliveryPhone
            request.deliveryContactName = deliveryContactName
            request.deliveryNotes = deliveryNotes.isEmpty ? nil : deliveryNotes
            
            // Details
            request.itemDescription = itemDescription
            request.additionalNotes = additionalNotes.isEmpty ? nil : additionalNotes
            
            // Costs
            request.distance = distance
            request.estimatedCost = estimatedCost
            request.rateTableId = rateTableId
            request.isPreferentialRate = isPreferential
            
            // Status
            request.status = .pending
            request.paymentMethod = .cash
            request.isPaid = false
            request.createdAt = Date()
            
            // Guardar en Firestore
            _ = try await DeliveryRequestService.shared.createRequest(request)
            
            isLoading = false
            showSuccess = true
            
        } catch {
            isLoading = false
            errorMessage = "Error al crear la solicitud: \(error.localizedDescription)"
            showError = true
        }
    }
    
    func resetForm() {
        pickupAddress = ""
        pickupNeighborhood = ""
        pickupContactName = ""
        pickupPhone = ""
        pickupNotes = ""
        
        deliveryAddress = ""
        deliveryNeighborhood = ""
        deliveryContactName = ""
        deliveryPhone = ""
        deliveryNotes = ""
        
        itemDescription = ""
        additionalNotes = ""
        
        distance = 0
        estimatedCost = 0
        isPreferential = false
        rateTableId = nil
    }
}
