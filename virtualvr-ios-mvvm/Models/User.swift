//
//  User.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 16/11/25.
//

import Foundation
import FirebaseFirestore

struct User: Codable, Identifiable, Sendable {
    @DocumentID var id: String?
    var uid: String
    var email: String
    var fullName: String
    var lastName: String
    var idCard: String
    var phone: String
    var address: String
    var neighborhood: String
    var profileImageURL: String?
    var registerDate: Date
    var isActive: Bool
    var isPreferential: Bool
    var rateTableId: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case uid
        case email
        case fullName
        case lastName
        case idCard
        case phone
        case address
        case neighborhood
        case profileImageURL
        case registerDate
        case isActive
        case isPreferential
        case rateTableId
    }
    
    init() {
        self.uid = ""
        self.email = ""
        self.fullName = ""
        self.lastName = ""
        self.idCard = ""
        self.phone = ""
        self.address = ""
        self.neighborhood = ""
        self.registerDate = Date()
        self.isActive = true
        self.isPreferential = false
        self.rateTableId = nil
    }
    
    // Constructor desde Firestore
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        _id = try container.decodeIfPresent(DocumentID<String>.self, forKey: .id) ?? DocumentID(wrappedValue: nil)
        uid = try container.decode(String.self, forKey: .uid)
        email = try container.decode(String.self, forKey: .email)
        fullName = try container.decode(String.self, forKey: .fullName)
        lastName = try container.decode(String.self, forKey: .lastName)
        idCard = try container.decode(String.self, forKey: .idCard)
        phone = try container.decode(String.self, forKey: .phone)
        address = try container.decode(String.self, forKey: .address)
        neighborhood = try container.decode(String.self, forKey: .neighborhood)
        profileImageURL = try container.decodeIfPresent(String.self, forKey: .profileImageURL)
        registerDate = try container.decode(Date.self, forKey: .registerDate)
        isActive = try container.decode(Bool.self, forKey: .isActive)
        isPreferential = try container.decodeIfPresent(Bool.self, forKey: .isPreferential) ?? false
        rateTableId = try container.decodeIfPresent(String.self, forKey: .rateTableId)
    }
}

// MARK: - Computed Properties

extension User {
    var displayName: String {
        "\(fullName) \(lastName)"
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
