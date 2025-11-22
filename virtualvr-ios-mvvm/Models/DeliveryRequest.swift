//
//  DeliveryRequest.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 20/11/25.
//

import Foundation
import FirebaseFirestore

// MARK: - Request Status

enum RequestStatus: String, Codable, Sendable {
    case pending = "pending"
    case accepted = "accepted"
    case pickedUp = "picked_up"
    case inTransit = "in_transit"
    case delivered = "delivered"
    case completed = "completed"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .pending: return "Pendiente"
        case .accepted: return "Aceptado"
        case .pickedUp: return "Recogido"
        case .inTransit: return "En Camino"
        case .delivered: return "Entregado"
        case .completed: return "Completado"
        case .cancelled: return "Cancelado"
        }
    }
    
    var color: String {
        switch self {
        case .pending: return "orange"
        case .accepted: return "blue"
        case .pickedUp: return "purple"
        case .inTransit: return "teal"
        case .delivered: return "green"
        case .completed: return "gray"
        case .cancelled: return "red"
        }
    }
    
    var icon: String {
        switch self {
        case .pending: return "clock.fill"
        case .accepted: return "checkmark.circle.fill"
        case .pickedUp: return "shippingbox.fill"
        case .inTransit: return "car.fill"
        case .delivered: return "checkmark.seal.fill"
        case .completed: return "checkmark.circle.fill"
        case .cancelled: return "xmark.circle.fill"
        }
    }
}

// MARK: - Payment Method

enum PaymentMethod: String, Codable, Sendable {
    case cash = "cash"
    case card = "card"
    case transfer = "transfer"
    
    var displayName: String {
        switch self {
        case .cash: return "Efectivo"
        case .card: return "Tarjeta"
        case .transfer: return "Transferencia"
        }
    }
}

// MARK: - Delivery Request

struct DeliveryRequest: Codable, Identifiable, Sendable {
    @DocumentID var id: String?
    
    // Cliente que solicita
    var clientId: String
    var clientName: String
    var clientPhone: String
    var clientEmail: String
    
    // Punto de Recogida (Punto A)
    var pickupAddress: String
    var pickupNeighborhood: String
    var pickupLatitude: Double
    var pickupLongitude: Double
    var pickupPhone: String
    var pickupContactName: String
    var pickupNotes: String?
    
    // Punto de Entrega (Punto B)
    var deliveryAddress: String
    var deliveryNeighborhood: String
    var deliveryLatitude: Double
    var deliveryLongitude: Double
    var deliveryPhone: String
    var deliveryContactName: String
    var deliveryNotes: String?
    
    // Detalles del Envío
    var itemDescription: String
    var additionalNotes: String?
    
    // Cálculos
    var distance: Double
    var estimatedCost: Double
    var finalCost: Double?
    
    // Estado
    var status: RequestStatus
    
    // Domiciliario Asignado
    var deliveryPersonId: String?
    var deliveryPersonName: String?
    var deliveryPersonPhone: String?
    var deliveryPersonPhotoURL: String?
    
    // Ubicación en Tiempo Real del Domiciliario
    var currentLatitude: Double?
    var currentLongitude: Double?
    var lastLocationUpdate: Date?
    
    // Pago
    var paymentMethod: PaymentMethod
    var isPaid: Bool
    var paidAt: Date?
    
    // Timestamps
    var createdAt: Date
    var acceptedAt: Date?
    var pickedUpAt: Date?
    var inTransitAt: Date?
    var deliveredAt: Date?
    var completedAt: Date?
    var cancelledAt: Date?
    
    // Calificación
    var rating: Int?
    var review: String?
    var ratedAt: Date?
    
    // Tarifa Aplicada
    var rateTableId: String?
    var isPreferentialRate: Bool
    
    // Ciudad (fijo para Cúcuta)
    var city: String = "Cúcuta"
    
    enum CodingKeys: String, CodingKey {
        case id
        case clientId, clientName, clientPhone, clientEmail
        case pickupAddress, pickupNeighborhood, pickupLatitude, pickupLongitude
        case pickupPhone, pickupContactName, pickupNotes
        case deliveryAddress, deliveryNeighborhood, deliveryLatitude, deliveryLongitude
        case deliveryPhone, deliveryContactName, deliveryNotes
        case itemDescription, additionalNotes
        case distance, estimatedCost, finalCost
        case status
        case deliveryPersonId, deliveryPersonName, deliveryPersonPhone, deliveryPersonPhotoURL
        case currentLatitude, currentLongitude, lastLocationUpdate
        case paymentMethod, isPaid, paidAt
        case createdAt, acceptedAt, pickedUpAt, inTransitAt, deliveredAt, completedAt, cancelledAt
        case rating, review, ratedAt
        case rateTableId, isPreferentialRate
        case city
    }
    
    init() {
        self.clientId = ""
        self.clientName = ""
        self.clientPhone = ""
        self.clientEmail = ""
        self.pickupAddress = ""
        self.pickupNeighborhood = ""
        self.pickupLatitude = 0.0
        self.pickupLongitude = 0.0
        self.pickupPhone = ""
        self.pickupContactName = ""
        self.deliveryAddress = ""
        self.deliveryNeighborhood = ""
        self.deliveryLatitude = 0.0
        self.deliveryLongitude = 0.0
        self.deliveryPhone = ""
        self.deliveryContactName = ""
        self.itemDescription = ""
        self.distance = 0.0
        self.estimatedCost = 0.0
        self.status = .pending
        self.paymentMethod = .cash
        self.isPaid = false
        self.createdAt = Date()
        self.isPreferentialRate = false
    }
    
    // Constructor desde Firestore
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        _id = try container.decodeIfPresent(DocumentID<String>.self, forKey: .id) ?? DocumentID(wrappedValue: nil)
        
        clientId = try container.decode(String.self, forKey: .clientId)
        clientName = try container.decode(String.self, forKey: .clientName)
        clientPhone = try container.decode(String.self, forKey: .clientPhone)
        clientEmail = try container.decode(String.self, forKey: .clientEmail)
        
        pickupAddress = try container.decode(String.self, forKey: .pickupAddress)
        pickupNeighborhood = try container.decode(String.self, forKey: .pickupNeighborhood)
        pickupLatitude = try container.decode(Double.self, forKey: .pickupLatitude)
        pickupLongitude = try container.decode(Double.self, forKey: .pickupLongitude)
        pickupPhone = try container.decode(String.self, forKey: .pickupPhone)
        pickupContactName = try container.decode(String.self, forKey: .pickupContactName)
        pickupNotes = try container.decodeIfPresent(String.self, forKey: .pickupNotes)
        
        deliveryAddress = try container.decode(String.self, forKey: .deliveryAddress)
        deliveryNeighborhood = try container.decode(String.self, forKey: .deliveryNeighborhood)
        deliveryLatitude = try container.decode(Double.self, forKey: .deliveryLatitude)
        deliveryLongitude = try container.decode(Double.self, forKey: .deliveryLongitude)
        deliveryPhone = try container.decode(String.self, forKey: .deliveryPhone)
        deliveryContactName = try container.decode(String.self, forKey: .deliveryContactName)
        deliveryNotes = try container.decodeIfPresent(String.self, forKey: .deliveryNotes)
        
        itemDescription = try container.decode(String.self, forKey: .itemDescription)
        additionalNotes = try container.decodeIfPresent(String.self, forKey: .additionalNotes)
        
        distance = try container.decode(Double.self, forKey: .distance)
        estimatedCost = try container.decode(Double.self, forKey: .estimatedCost)
        finalCost = try container.decodeIfPresent(Double.self, forKey: .finalCost)
        
        status = try container.decode(RequestStatus.self, forKey: .status)
        
        deliveryPersonId = try container.decodeIfPresent(String.self, forKey: .deliveryPersonId)
        deliveryPersonName = try container.decodeIfPresent(String.self, forKey: .deliveryPersonName)
        deliveryPersonPhone = try container.decodeIfPresent(String.self, forKey: .deliveryPersonPhone)
        deliveryPersonPhotoURL = try container.decodeIfPresent(String.self, forKey: .deliveryPersonPhotoURL)
        
        currentLatitude = try container.decodeIfPresent(Double.self, forKey: .currentLatitude)
        currentLongitude = try container.decodeIfPresent(Double.self, forKey: .currentLongitude)
        lastLocationUpdate = try container.decodeIfPresent(Date.self, forKey: .lastLocationUpdate)
        
        paymentMethod = try container.decode(PaymentMethod.self, forKey: .paymentMethod)
        isPaid = try container.decode(Bool.self, forKey: .isPaid)
        paidAt = try container.decodeIfPresent(Date.self, forKey: .paidAt)
        
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        acceptedAt = try container.decodeIfPresent(Date.self, forKey: .acceptedAt)
        pickedUpAt = try container.decodeIfPresent(Date.self, forKey: .pickedUpAt)
        inTransitAt = try container.decodeIfPresent(Date.self, forKey: .inTransitAt)
        deliveredAt = try container.decodeIfPresent(Date.self, forKey: .deliveredAt)
        completedAt = try container.decodeIfPresent(Date.self, forKey: .completedAt)
        cancelledAt = try container.decodeIfPresent(Date.self, forKey: .cancelledAt)
        
        rating = try container.decodeIfPresent(Int.self, forKey: .rating)
        review = try container.decodeIfPresent(String.self, forKey: .review)
        ratedAt = try container.decodeIfPresent(Date.self, forKey: .ratedAt)
        
        rateTableId = try container.decodeIfPresent(String.self, forKey: .rateTableId)
        isPreferentialRate = try container.decodeIfPresent(Bool.self, forKey: .isPreferentialRate) ?? false
        
        city = try container.decodeIfPresent(String.self, forKey: .city) ?? "Cúcuta"
    }
}

// MARK: - Computed Properties

extension DeliveryRequest {
    var formattedCost: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "COP"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: estimatedCost)) ?? "$\(Int(estimatedCost))"
    }
    
    var formattedDistance: String {
        String(format: "%.2f km", distance)
    }
    
    var isActive: Bool {
        [.accepted, .pickedUp, .inTransit].contains(status)
    }
    
    var canBeRated: Bool {
        status == .delivered && rating == nil
    }
    
    var summary: String {
        "De \(pickupNeighborhood) a \(deliveryNeighborhood)"
    }
}
