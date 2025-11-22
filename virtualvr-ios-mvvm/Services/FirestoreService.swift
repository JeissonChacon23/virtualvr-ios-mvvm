//
//  FirestoreService.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 16/11/25.
//

import Foundation
import FirebaseFirestore

@MainActor
class FirestoreService {
    static let shared = FirestoreService()
    private let db = Firestore.firestore()
    
    private init() {}
    
    // MARK: - Users
    
    func createUser(_ user: User) async throws {
        let encoder = Firestore.Encoder()
        let data = try encoder.encode(user)
        try await db.collection("users").document(user.uid).setData(data)
    }
    
    func getUser(uid: String) async throws -> User {
        let document = try await db.collection("users").document(uid).getDocument()
        guard let data = document.data() else {
            throw FirestoreError.documentNotFound
        }
        let decoder = Firestore.Decoder()
        return try decoder.decode(User.self, from: data)
    }
    
    func updateUser(_ user: User) async throws {
        let encoder = Firestore.Encoder()
        let data = try encoder.encode(user)
        try await db.collection("users").document(user.uid).updateData(data)
    }
    
    func updateUserPreferentialStatus(uid: String, isPreferential: Bool, rateTableId: String?) async throws {
        var updateData: [String: Any] = ["isPreferential": isPreferential]
        if let rateTableId = rateTableId {
            updateData["rateTableId"] = rateTableId
        }
        try await db.collection("users").document(uid).updateData(updateData)
    }
    
    // MARK: - Deliveries (Domiciliarios)
    
    func createDelivery(_ delivery: Delivery) async throws {
        let encoder = Firestore.Encoder()
        let data = try encoder.encode(delivery)
        try await db.collection("deliveries").document(delivery.uid).setData(data)
    }
    
    func getDelivery(uid: String) async throws -> Delivery {
        let document = try await db.collection("deliveries").document(uid).getDocument()
        guard let data = document.data() else {
            throw FirestoreError.documentNotFound
        }
        let decoder = Firestore.Decoder()
        return try decoder.decode(Delivery.self, from: data)
    }
    
    func updateDelivery(_ delivery: Delivery) async throws {
        let encoder = Firestore.Encoder()
        let data = try encoder.encode(delivery)
        try await db.collection("deliveries").document(delivery.uid).updateData(data)
    }
    
    func updateDeliveryStatus(uid: String, status: DeliveryStatus) async throws {
        try await db.collection("deliveries").document(uid).updateData([
            "status": status.rawValue
        ])
    }
    
    func checkDeliveryProfileComplete(uid: String) async throws -> Bool {
        let delivery = try await getDelivery(uid: uid)
        return delivery.isProfileComplete
    }
    
    func getAvailableDeliveries() async throws -> [Delivery] {
        let snapshot = try await db.collection("deliveries")
            .whereField("status", isEqualTo: DeliveryStatus.available.rawValue)
            .whereField("isActive", isEqualTo: true)
            .whereField("isApproved", isEqualTo: true)
            .whereField("isProfileComplete", isEqualTo: true)
            .getDocuments()
        
        let decoder = Firestore.Decoder()
        return try snapshot.documents.compactMap { doc in
            try decoder.decode(Delivery.self, from: doc.data())
        }
    }
    
    // MARK: - Delivery Requests (Solicitudes de Domicilio)
    
    func createDeliveryRequest(_ request: DeliveryRequest) async throws -> String {
        let encoder = Firestore.Encoder()
        let data = try encoder.encode(request)
        let docRef = try await db.collection("deliveryRequests").addDocument(data: data)
        return docRef.documentID
    }
    
    func getDeliveryRequest(id: String) async throws -> DeliveryRequest {
        let document = try await db.collection("deliveryRequests").document(id).getDocument()
        guard let data = document.data() else {
            throw FirestoreError.documentNotFound
        }
        let decoder = Firestore.Decoder()
        return try decoder.decode(DeliveryRequest.self, from: data)
    }
    
    func updateDeliveryRequestStatus(id: String, status: RequestStatus) async throws {
        var updateData: [String: Any] = ["status": status.rawValue]
        
        switch status {
        case .accepted:
            updateData["acceptedAt"] = Timestamp(date: Date())
        case .pickedUp:
            updateData["pickedUpAt"] = Timestamp(date: Date())
        case .inTransit:
            updateData["inTransitAt"] = Timestamp(date: Date())
        case .delivered:
            updateData["deliveredAt"] = Timestamp(date: Date())
        case .completed:
            updateData["completedAt"] = Timestamp(date: Date())
        case .cancelled:
            updateData["cancelledAt"] = Timestamp(date: Date())
        default:
            break
        }
        
        try await db.collection("deliveryRequests").document(id).updateData(updateData)
    }
    
    func assignDeliveryPerson(requestId: String, deliveryPersonId: String, deliveryPersonName: String, deliveryPersonPhone: String) async throws {
        try await db.collection("deliveryRequests").document(requestId).updateData([
            "deliveryPersonId": deliveryPersonId,
            "deliveryPersonName": deliveryPersonName,
            "deliveryPersonPhone": deliveryPersonPhone,
            "status": RequestStatus.accepted.rawValue,
            "acceptedAt": Timestamp(date: Date())
        ])
    }
    
    // MARK: - Queries - Delivery Requests
    
    func getPendingDeliveryRequests() async throws -> [DeliveryRequest] {
        let snapshot = try await db.collection("deliveryRequests")
            .whereField("status", isEqualTo: RequestStatus.pending.rawValue)
            .order(by: "createdAt", descending: false)
            .getDocuments()
        
        let decoder = Firestore.Decoder()
        return try snapshot.documents.compactMap { doc in
            try decoder.decode(DeliveryRequest.self, from: doc.data())
        }
    }
    
    func getDeliveryPersonRequests(deliveryPersonId: String) async throws -> [DeliveryRequest] {
        let snapshot = try await db.collection("deliveryRequests")
            .whereField("deliveryPersonId", isEqualTo: deliveryPersonId)
            .order(by: "createdAt", descending: true)
            .getDocuments()
        
        let decoder = Firestore.Decoder()
        return try snapshot.documents.compactMap { doc in
            try decoder.decode(DeliveryRequest.self, from: doc.data())
        }
    }
    
    func getUserDeliveryRequests(userId: String) async throws -> [DeliveryRequest] {
        let snapshot = try await db.collection("deliveryRequests")
            .whereField("clientId", isEqualTo: userId)
            .order(by: "createdAt", descending: true)
            .getDocuments()
        
        let decoder = Firestore.Decoder()
        return try snapshot.documents.compactMap { doc in
            try decoder.decode(DeliveryRequest.self, from: doc.data())
        }
    }
    
    func getActiveDeliveryRequests() async throws -> [DeliveryRequest] {
        let snapshot = try await db.collection("deliveryRequests")
            .whereField("status", in: [
                RequestStatus.accepted.rawValue,
                RequestStatus.pickedUp.rawValue,
                RequestStatus.inTransit.rawValue
            ])
            .order(by: "createdAt", descending: true)
            .getDocuments()
        
        let decoder = Firestore.Decoder()
        return try snapshot.documents.compactMap { doc in
            try decoder.decode(DeliveryRequest.self, from: doc.data())
        }
    }
    
    // MARK: - Rate Tables (Tablas de Tarifas)
    
    func createRateTable(_ rateTable: RateTable) async throws -> String {
        let data = rateTable.toDictionary()
        let docRef = try await db.collection("rateTables").addDocument(data: data)
        return docRef.documentID
    }
    
    func getRateTable(id: String) async throws -> RateTable {
        let document = try await db.collection("rateTables").document(id).getDocument()
        guard let data = document.data() else {
            throw FirestoreError.documentNotFound
        }
        let decoder = Firestore.Decoder()
        return try decoder.decode(RateTable.self, from: data)
    }
    
    func getDefaultRateTable() async throws -> RateTable? {
        let snapshot = try await db.collection("rateTables")
            .whereField("isDefault", isEqualTo: true)
            .whereField("isActive", isEqualTo: true)
            .limit(to: 1)
            .getDocuments()
        
        guard let doc = snapshot.documents.first else {
            return nil
        }
        
        let decoder = Firestore.Decoder()
        return try decoder.decode(RateTable.self, from: doc.data())
    }
    
    func getAllRateTables() async throws -> [RateTable] {
        let snapshot = try await db.collection("rateTables")
            .whereField("isActive", isEqualTo: true)
            .order(by: "createdAt", descending: true)
            .getDocuments()
        
        let decoder = Firestore.Decoder()
        return try snapshot.documents.compactMap { doc in
            try decoder.decode(RateTable.self, from: doc.data())
        }
    }
    
    func updateRateTable(_ rateTable: RateTable) async throws {
        guard let id = rateTable.id else {
            throw FirestoreError.missingDocumentID
        }
        
        var data = rateTable.toDictionary()
        data["updatedAt"] = Timestamp(date: Date())
        
        try await db.collection("rateTables").document(id).updateData(data)
    }
    
    func deleteRateTable(id: String) async throws {
        try await db.collection("rateTables").document(id).updateData([
            "isActive": false,
            "updatedAt": Timestamp(date: Date())
        ])
    }
}

// MARK: - Custom Errors

enum FirestoreError: LocalizedError, Sendable {
    case documentNotFound
    case missingDocumentID
    case encodingError
    case decodingError
    
    var errorDescription: String? {
        switch self {
        case .documentNotFound:
            return "Documento no encontrado"
        case .missingDocumentID:
            return "ID de documento faltante"
        case .encodingError:
            return "Error al codificar datos"
        case .decodingError:
            return "Error al decodificar datos"
        }
    }
}
