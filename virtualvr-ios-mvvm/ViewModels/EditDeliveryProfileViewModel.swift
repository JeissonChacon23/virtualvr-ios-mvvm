//
//  EditDeliveryProfileViewModel.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 22/11/25.
//

import Foundation
import Observation

@MainActor
@Observable
class EditDeliveryProfileViewModel {
    var profile: Delivery
    var isLoading = false
    var showError = false
    var showSuccess = false
    var errorMessage = ""
    
    private let firestoreService = FirestoreService.shared
    
    init(delivery: Delivery) {
        self.profile = delivery
    }
    
    var completionProgress: Double {
        var completed: Double = 0
        let total: Double = 20
        
        if !profile.firstName.isEmpty { completed += 1 }
        if !profile.lastName.isEmpty { completed += 1 }
        if !profile.idCard.isEmpty { completed += 1 }
        if !profile.phone.isEmpty { completed += 1 }
        if !profile.address.isEmpty { completed += 1 }
        if !profile.neighborhood.isEmpty { completed += 1 }
        if !profile.bloodType.isEmpty { completed += 1 }
        if !profile.emergencyContactName.isEmpty { completed += 1 }
        if !profile.emergencyContactPhone.isEmpty { completed += 1 }
        if !profile.vehiclePlate.isEmpty { completed += 1 }
        if !profile.vehicleBrand.isEmpty { completed += 1 }
        if !profile.vehicleModel.isEmpty { completed += 1 }
        if !profile.vehicleColor.isEmpty { completed += 1 }
        if profile.soatExpiryDate != nil { completed += 1 }
        if profile.technicalReviewExpiryDate != nil { completed += 1 }
        if !profile.drivingLicenseNumber.isEmpty { completed += 1 }
        if !profile.drivingLicenseCategory.isEmpty { completed += 1 }
        if profile.drivingLicenseExpiry != nil { completed += 1 }
        if !profile.bankName.isEmpty { completed += 1 }
        if !profile.accountNumber.isEmpty { completed += 1 }
        
        return completed / total
    }
    
    var canSave: Bool {
        return !profile.firstName.isEmpty &&
               !profile.lastName.isEmpty &&
               !profile.idCard.isEmpty &&
               !profile.phone.isEmpty &&
               !profile.address.isEmpty &&
               !profile.neighborhood.isEmpty &&
               !profile.bloodType.isEmpty &&
               !profile.emergencyContactName.isEmpty &&
               !profile.emergencyContactPhone.isEmpty &&
               !profile.vehiclePlate.isEmpty &&
               !profile.vehicleBrand.isEmpty &&
               !profile.vehicleModel.isEmpty &&
               !profile.vehicleColor.isEmpty &&
               profile.soatExpiryDate != nil &&
               profile.technicalReviewExpiryDate != nil &&
               !profile.drivingLicenseNumber.isEmpty &&
               !profile.drivingLicenseCategory.isEmpty &&
               profile.drivingLicenseExpiry != nil &&
               !profile.bankName.isEmpty &&
               !profile.accountNumber.isEmpty
    }
    
    func saveProfile() {
        guard canSave else {
            errorMessage = "Por favor completa todos los campos obligatorios"
            showError = true
            return
        }
        
        isLoading = true
        
        Task {
            do {
                profile.isProfileComplete = true
                
                try await firestoreService.updateDelivery(profile)
                
                isLoading = false
                showSuccess = true
            } catch {
                isLoading = false
                errorMessage = "Error al actualizar el perfil: \(error.localizedDescription)"
                showError = true
            }
        }
    }
}
