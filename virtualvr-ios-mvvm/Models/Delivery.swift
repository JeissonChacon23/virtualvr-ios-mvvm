//
//  Delivery.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 16/11/25.
//

import Foundation
import FirebaseFirestore

enum VehicleType: String, Codable, CaseIterable, Sendable {
    case motorcycle = "Motorcycle"
    case bicycle = "Bicycle"
    case car = "Car"
    case scooter = "Scooter"
    
    var displayName: String {
        switch self {
        case .motorcycle: return "Motocicleta"
        case .bicycle: return "Bicicleta"
        case .car: return "Automóvil"
        case .scooter: return "Scooter"
        }
    }
}

enum BankAccountType: String, Codable, CaseIterable, Sendable {
    case savings = "Savings"
    case checking = "Checking"
    
    var displayName: String {
        switch self {
        case .savings: return "Ahorros"
        case .checking: return "Corriente"
        }
    }
}

enum DeliveryStatus: String, Codable, Sendable {
    case offline = "offline"
    case available = "available"
    case busy = "busy"
    
    var displayName: String {
        switch self {
        case .offline: return "Desconectado"
        case .available: return "Disponible"
        case .busy: return "Ocupado"
        }
    }
}

struct Delivery: Codable, Identifiable, Sendable {
    @DocumentID var id: String?
    var uid: String
    var email: String
    
    // Personal Info
    var firstName: String
    var lastName: String
    var idCard: String
    var phone: String
    
    // Address (solo Cúcuta)
    var address: String
    var neighborhood: String
    
    // Personal Data
    var birthDate: Date
    var bloodType: String
    var emergencyContactName: String
    var emergencyContactPhone: String
    
    // Vehicle Info
    var vehicleType: VehicleType
    var vehiclePlate: String
    var vehicleBrand: String
    var vehicleModel: String
    var vehicleColor: String
    var soatExpiryDate: Date?
    var technicalReviewExpiryDate: Date?
    
    // Driving License
    var drivingLicenseNumber: String
    var drivingLicenseCategory: String
    var drivingLicenseExpiry: Date?
    
    // Bank Info
    var bankName: String
    var accountType: BankAccountType
    var accountNumber: String
    
    // Work Preferences
    var acceptsMessaging: Bool
    var acceptsErrands: Bool
    var acceptsTransport: Bool
    var maxDeliveryDistance: Double
    
    // Status
    var isProfileComplete: Bool
    var status: DeliveryStatus
    var currentOrderId: String?
    var registerDate: Date
    var isActive: Bool
    var isApproved: Bool
    
    // Statistics
    var totalDeliveries: Int
    var rating: Double
    var totalEarnings: Double
    
    enum CodingKeys: String, CodingKey {
        case id
        case uid
        case email
        case firstName
        case lastName
        case idCard
        case phone
        case address
        case neighborhood
        case birthDate
        case bloodType
        case emergencyContactName
        case emergencyContactPhone
        case vehicleType
        case vehiclePlate
        case vehicleBrand
        case vehicleModel
        case vehicleColor
        case soatExpiryDate
        case technicalReviewExpiryDate
        case drivingLicenseNumber
        case drivingLicenseCategory
        case drivingLicenseExpiry
        case bankName
        case accountType
        case accountNumber
        case acceptsMessaging
        case acceptsErrands
        case acceptsTransport
        case maxDeliveryDistance
        case isProfileComplete
        case status
        case currentOrderId
        case registerDate
        case isActive
        case isApproved
        case totalDeliveries
        case rating
        case totalEarnings
    }
    
    init() {
        self.uid = ""
        self.email = ""
        self.firstName = ""
        self.lastName = ""
        self.idCard = ""
        self.phone = ""
        self.address = ""
        self.neighborhood = ""
        self.birthDate = Date()
        self.bloodType = ""
        self.emergencyContactName = ""
        self.emergencyContactPhone = ""
        self.vehicleType = .motorcycle
        self.vehiclePlate = ""
        self.vehicleBrand = ""
        self.vehicleModel = ""
        self.vehicleColor = ""
        self.drivingLicenseNumber = ""
        self.drivingLicenseCategory = ""
        self.bankName = ""
        self.accountType = .savings
        self.accountNumber = ""
        self.acceptsMessaging = true
        self.acceptsErrands = true
        self.acceptsTransport = false
        self.maxDeliveryDistance = 10.0
        self.isProfileComplete = false
        self.status = .offline
        self.registerDate = Date()
        self.isActive = true
        self.isApproved = false
        self.totalDeliveries = 0
        self.rating = 0.0
        self.totalEarnings = 0.0
    }
    
    // Constructor desde Firestore con manejo de errores
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        _id = try container.decodeIfPresent(DocumentID<String>.self, forKey: .id) ?? DocumentID(wrappedValue: nil)
        uid = try container.decode(String.self, forKey: .uid)
        email = try container.decode(String.self, forKey: .email)
        
        // Personal Info
        firstName = try container.decode(String.self, forKey: .firstName)
        lastName = try container.decode(String.self, forKey: .lastName)
        idCard = try container.decode(String.self, forKey: .idCard)
        phone = try container.decode(String.self, forKey: .phone)
        
        // Address
        address = try container.decode(String.self, forKey: .address)
        neighborhood = try container.decode(String.self, forKey: .neighborhood)
        
        // Personal Data
        birthDate = try container.decode(Date.self, forKey: .birthDate)
        bloodType = try container.decode(String.self, forKey: .bloodType)
        emergencyContactName = try container.decode(String.self, forKey: .emergencyContactName)
        emergencyContactPhone = try container.decode(String.self, forKey: .emergencyContactPhone)
        
        // Vehicle Info
        vehicleType = try container.decode(VehicleType.self, forKey: .vehicleType)
        vehiclePlate = try container.decode(String.self, forKey: .vehiclePlate)
        vehicleBrand = try container.decode(String.self, forKey: .vehicleBrand)
        vehicleModel = try container.decode(String.self, forKey: .vehicleModel)
        vehicleColor = try container.decode(String.self, forKey: .vehicleColor)
        soatExpiryDate = try container.decodeIfPresent(Date.self, forKey: .soatExpiryDate)
        technicalReviewExpiryDate = try container.decodeIfPresent(Date.self, forKey: .technicalReviewExpiryDate)
        
        // Driving License
        drivingLicenseNumber = try container.decode(String.self, forKey: .drivingLicenseNumber)
        drivingLicenseCategory = try container.decode(String.self, forKey: .drivingLicenseCategory)
        drivingLicenseExpiry = try container.decodeIfPresent(Date.self, forKey: .drivingLicenseExpiry)
        
        // Bank Info
        bankName = try container.decode(String.self, forKey: .bankName)
        accountType = try container.decode(BankAccountType.self, forKey: .accountType)
        accountNumber = try container.decode(String.self, forKey: .accountNumber)
        
        // Work Preferences
        acceptsMessaging = try container.decode(Bool.self, forKey: .acceptsMessaging)
        acceptsErrands = try container.decode(Bool.self, forKey: .acceptsErrands)
        acceptsTransport = try container.decode(Bool.self, forKey: .acceptsTransport)
        maxDeliveryDistance = try container.decode(Double.self, forKey: .maxDeliveryDistance)
        
        // Status
        isProfileComplete = try container.decode(Bool.self, forKey: .isProfileComplete)
        status = try container.decode(DeliveryStatus.self, forKey: .status)
        currentOrderId = try container.decodeIfPresent(String.self, forKey: .currentOrderId)
        registerDate = try container.decode(Date.self, forKey: .registerDate)
        isActive = try container.decode(Bool.self, forKey: .isActive)
        isApproved = try container.decode(Bool.self, forKey: .isApproved)
        
        // Statistics
        totalDeliveries = try container.decode(Int.self, forKey: .totalDeliveries)
        rating = try container.decode(Double.self, forKey: .rating)
        totalEarnings = try container.decode(Double.self, forKey: .totalEarnings)
    }
}

// MARK: - Computed Properties

extension Delivery {
    var fullName: String {
        "\(firstName) \(lastName)"
    }
    
    // Valores fijos para Cúcuta (solo lectura)
    var city: String {
        "Cúcuta"
    }
    
    var state: String {
        "Norte de Santander"
    }
    
    var country: String {
        "Colombia"
    }
}
