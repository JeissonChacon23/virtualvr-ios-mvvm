//
//  Constants.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 16/11/25.
//

import Foundation

struct FirebaseCollections {
    static let users = "users"
    static let deliveries = "deliveries"
    static let shops = "shops"
    static let orders = "orders"
}

struct ValidationRules {
    static let minPasswordLength = 6
    static let phoneNumberLength = 10
    static let idCardMinLength = 6
    static let maxDeliveryDistance: Double = 50.0
    static let minDeliveryDistance: Double = 1.0
}

struct AppStrings {
    // User Types
    static let userTypeUser = "Usuario"
    static let userTypeDelivery = "Domiciliario"
    static let userTypeShop = "Comercio"
    
    // Error Messages
    static let errorGeneric = "Ha ocurrido un error"
    static let errorNetwork = "Error de conexión"
    static let errorInvalidData = "Datos inválidos"
    
    // Success Messages
    static let successProfileSaved = "Perfil guardado exitosamente"
    static let successOrderCreated = "Pedido creado exitosamente"
}
