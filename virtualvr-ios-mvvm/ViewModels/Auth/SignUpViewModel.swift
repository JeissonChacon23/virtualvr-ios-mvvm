//
//  SignUpViewModel.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 16/11/25.
//

import Foundation
import SwiftUI
import Observation

@MainActor
@Observable
class SignUpViewModel {
    let userType: UserType
    
    // Personal Info (ambos tipos)
    var fullName = ""
    var lastName = ""
    var idCard = ""
    var phone = ""
    
    // Address (ambos tipos - solo Cúcuta)
    var address = ""
    var neighborhood = ""
    
    // Account Info (ambos tipos - AL FINAL)
    var email = ""
    var password = ""
    var confirmPassword = ""
    
    // Personal Data (solo delivery)
    var birthDate = Date()
    var bloodType = ""
    var emergencyContactName = ""
    var emergencyContactPhone = ""
    
    // Vehicle Info (solo delivery)
    var vehicleType: VehicleType = .motorcycle
    var vehiclePlate = ""
    var vehicleBrand = ""
    var vehicleModel = ""
    var vehicleColor = ""
    var soatExpiryDate = Date()
    var technicalReviewExpiryDate = Date()
    
    // Driving License (solo delivery)
    var drivingLicenseNumber = ""
    var drivingLicenseCategory = ""
    var drivingLicenseExpiry = Date()
    
    // Bank Info (solo delivery)
    var bankName = ""
    var accountType: BankAccountType = .savings
    var accountNumber = ""
    
    // Work Preferences (solo delivery)
    var acceptsMessaging = true
    var acceptsErrands = true
    var acceptsTransport = false
    var maxDeliveryDistance: Double = 10.0
    
    // UI State
    var isLoading = false
    var showError = false
    var showSuccess = false
    var errorMessage = ""
    
    private let authService = AuthService.shared
    private let firestoreService = FirestoreService.shared
    
    init(userType: UserType) {
        self.userType = userType
    }
    
    // MARK: - Validation
    
    var isValid: Bool {
        let basicValidation = Validators.isNotEmpty(fullName) &&
                             Validators.isNotEmpty(lastName) &&
                             Validators.isValidIDCard(idCard) &&
                             Validators.isValidPhone(phone) &&
                             Validators.isNotEmpty(address) &&
                             Validators.isNotEmpty(neighborhood) &&
                             Validators.isValidEmail(email) &&
                             Validators.isValidPassword(password) &&
                             password == confirmPassword
        
        if userType == .user {
            return basicValidation
        } else {
            return basicValidation &&
                   Validators.isNotEmpty(bloodType) &&
                   Validators.isNotEmpty(emergencyContactName) &&
                   Validators.isValidPhone(emergencyContactPhone) &&
                   Validators.isNotEmpty(vehiclePlate) &&
                   Validators.isNotEmpty(vehicleBrand) &&
                   Validators.isNotEmpty(vehicleModel) &&
                   Validators.isNotEmpty(vehicleColor) &&
                   Validators.isNotEmpty(drivingLicenseNumber) &&
                   Validators.isNotEmpty(drivingLicenseCategory) &&
                   Validators.isNotEmpty(bankName) &&
                   Validators.isNotEmpty(accountNumber)
        }
    }
    
    var completionProgress: Double {
        if userType == .delivery {
            var completed: Double = 0
            let total: Double = 23
            
            // Personal Info (4)
            if Validators.isNotEmpty(fullName) { completed += 1 }
            if Validators.isNotEmpty(lastName) { completed += 1 }
            if Validators.isValidIDCard(idCard) { completed += 1 }
            if Validators.isValidPhone(phone) { completed += 1 }
            
            // Address (2)
            if Validators.isNotEmpty(address) { completed += 1 }
            if Validators.isNotEmpty(neighborhood) { completed += 1 }
            
            // Personal Data (4)
            if Validators.isNotEmpty(bloodType) { completed += 1 }
            if Validators.isNotEmpty(emergencyContactName) { completed += 1 }
            if Validators.isValidPhone(emergencyContactPhone) { completed += 1 }
            completed += 1 // birthDate (siempre tiene valor)
            
            // Vehicle (5)
            if Validators.isNotEmpty(vehiclePlate) { completed += 1 }
            if Validators.isNotEmpty(vehicleBrand) { completed += 1 }
            if Validators.isNotEmpty(vehicleModel) { completed += 1 }
            if Validators.isNotEmpty(vehicleColor) { completed += 1 }
            completed += 1 // vehicleType (siempre tiene valor)
            
            // License (2)
            if Validators.isNotEmpty(drivingLicenseNumber) { completed += 1 }
            if Validators.isNotEmpty(drivingLicenseCategory) { completed += 1 }
            
            // Bank (2)
            if Validators.isNotEmpty(bankName) { completed += 1 }
            if Validators.isNotEmpty(accountNumber) { completed += 1 }
            
            // Account (3)
            if Validators.isValidEmail(email) { completed += 1 }
            if Validators.isValidPassword(password) { completed += 1 }
            if password == confirmPassword && !password.isEmpty { completed += 1 }
            
            let progress = completed / total
            return max(0.0, min(1.0, progress))
        } else {
            var completed: Double = 0
            let total: Double = 8
            
            // Personal Info (4)
            if Validators.isNotEmpty(fullName) { completed += 1 }
            if Validators.isNotEmpty(lastName) { completed += 1 }
            if Validators.isValidIDCard(idCard) { completed += 1 }
            if Validators.isValidPhone(phone) { completed += 1 }
            
            // Address (2)
            if Validators.isNotEmpty(address) { completed += 1 }
            if Validators.isNotEmpty(neighborhood) { completed += 1 }
            
            // Account (2)
            if Validators.isValidEmail(email) { completed += 1 }
            if Validators.isValidPassword(password) && password == confirmPassword { completed += 1 }
            
            let progress = completed / total
            return max(0.0, min(1.0, progress))
        }
    }
    
    // MARK: - Registration
    
    func signUp() async {
        guard isValid else {
            errorMessage = "Por favor completa todos los campos correctamente"
            showError = true
            return
        }
        
        isLoading = true
        
        do {
            print("🔵 Intentando crear usuario en Auth...")
            let uid = try await authService.signUp(
                email: email,
                password: password,
                userType: userType
            )
            print("✅ Usuario creado en Auth con UID: \(uid)")
            
            if userType == .user {
                print("🔵 Creando perfil de usuario en Firestore...")
                try await createUserProfile(uid: uid)
                print("✅ Perfil de usuario creado exitosamente")
            } else {
                print("🔵 Creando perfil completo de delivery en Firestore...")
                try await createDeliveryProfile(uid: uid)
                print("✅ Perfil completo de delivery creado exitosamente")
            }
            
            isLoading = false
            showSuccess = true
        } catch let error as AuthError {
            isLoading = false
            errorMessage = error.errorDescription ?? "Error al registrar"
            showError = true
            print("❌ AuthError: \(error)")
        } catch {
            isLoading = false
            errorMessage = "Error: \(error.localizedDescription)"
            showError = true
            print("❌ Error completo: \(error)")
        }
    }
    
    // MARK: - Private Methods
    
    private func createUserProfile(uid: String) async throws {
        var user = User()
        user.uid = uid
        user.email = email
        user.fullName = fullName
        user.lastName = lastName
        user.idCard = idCard
        user.phone = phone
        user.address = address
        user.neighborhood = neighborhood
        user.registerDate = Date()
        user.isActive = true
        
        try await firestoreService.createUser(user)
    }
    
    private func createDeliveryProfile(uid: String) async throws {
        var delivery = Delivery()
        delivery.uid = uid
        delivery.email = email
        
        // Personal Info
        delivery.firstName = fullName
        delivery.lastName = lastName
        delivery.idCard = idCard
        delivery.phone = phone
        
        // Address
        delivery.address = address
        delivery.neighborhood = neighborhood
        
        // Personal Data
        delivery.birthDate = birthDate
        delivery.bloodType = bloodType
        delivery.emergencyContactName = emergencyContactName
        delivery.emergencyContactPhone = emergencyContactPhone
        
        // Vehicle Info
        delivery.vehicleType = vehicleType
        delivery.vehiclePlate = vehiclePlate
        delivery.vehicleBrand = vehicleBrand
        delivery.vehicleModel = vehicleModel
        delivery.vehicleColor = vehicleColor
        delivery.soatExpiryDate = soatExpiryDate
        delivery.technicalReviewExpiryDate = technicalReviewExpiryDate
        
        // Driving License
        delivery.drivingLicenseNumber = drivingLicenseNumber
        delivery.drivingLicenseCategory = drivingLicenseCategory
        delivery.drivingLicenseExpiry = drivingLicenseExpiry
        
        // Bank Info
        delivery.bankName = bankName
        delivery.accountType = accountType
        delivery.accountNumber = accountNumber
        
        // Work Preferences
        delivery.acceptsMessaging = acceptsMessaging
        delivery.acceptsErrands = acceptsErrands
        delivery.acceptsTransport = acceptsTransport
        delivery.maxDeliveryDistance = maxDeliveryDistance
        
        // Status
        delivery.registerDate = Date()
        delivery.isActive = true
        delivery.isProfileComplete = true
        delivery.isApproved = false
        
        try await firestoreService.createDelivery(delivery)
    }
}
