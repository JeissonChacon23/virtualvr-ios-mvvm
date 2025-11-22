//
//  DeliveryRequestService.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 20/11/25.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth

@MainActor
class DeliveryRequestService {
    static let shared = DeliveryRequestService()
    private let db = Firestore.firestore()
    
    private init() {}
    
    // MARK: - Crear Solicitud
    
    func createRequest(_ request: DeliveryRequest) async throws -> String {
        print("🔵 Creando solicitud de domicilio...")
        
        let encoder = Firestore.Encoder()
        let data = try encoder.encode(request)
        
        let docRef = try await db.collection("deliveryRequests").addDocument(data: data)
        
        print("✅ Solicitud creada con ID: \(docRef.documentID)")
        return docRef.documentID
    }
    
    // MARK: - Obtener Solicitudes del Usuario
    
    func getUserRequests(userId: String) async throws -> [DeliveryRequest] {
        print("🔵 Obteniendo solicitudes del usuario: \(userId)")
        
        let snapshot = try await db.collection("deliveryRequests")
            .whereField("clientId", isEqualTo: userId)
            .order(by: "createdAt", descending: true)
            .getDocuments()
        
        let decoder = Firestore.Decoder()
        let requests = try snapshot.documents.compactMap { doc -> DeliveryRequest? in
            try decoder.decode(DeliveryRequest.self, from: doc.data())
        }
        
        print("✅ \(requests.count) solicitudes encontradas")
        return requests
    }
    
    // MARK: - Obtener Solicitud por ID
    
    func getRequest(id: String) async throws -> DeliveryRequest {
        let document = try await db.collection("deliveryRequests").document(id).getDocument()
        
        guard let data = document.data() else {
            throw DeliveryRequestError.requestNotFound
        }
        
        let decoder = Firestore.Decoder()
        return try decoder.decode(DeliveryRequest.self, from: data)
    }
    
    // MARK: - Actualizar Estado
    
    func updateStatus(requestId: String, status: RequestStatus) async throws {
        print("🔵 Actualizando estado de solicitud \(requestId) a: \(status.rawValue)")
        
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
        
        try await db.collection("deliveryRequests").document(requestId).updateData(updateData)
        print("✅ Estado actualizado")
    }
    
    // MARK: - Cancelar Solicitud
    
    func cancelRequest(requestId: String, reason: String? = nil) async throws {
        var updateData: [String: Any] = [
            "status": RequestStatus.cancelled.rawValue,
            "cancelledAt": Timestamp(date: Date())
        ]
        
        if let reason = reason {
            updateData["cancellationReason"] = reason
        }
        
        try await db.collection("deliveryRequests").document(requestId).updateData(updateData)
        print("✅ Solicitud cancelada")
    }
    
    // MARK: - Escuchar Cambios en Tiempo Real
    
    // ✅ CORRECCIÓN: Remover nonisolated y mantener @MainActor
    func listenToUserRequests(
        userId: String,
        completion: @escaping @Sendable ([DeliveryRequest]) -> Void
    ) -> ListenerRegistration {
        return db.collection("deliveryRequests")
            .whereField("clientId", isEqualTo: userId)
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { snapshot, error in
                guard let documents = snapshot?.documents else {
                    print("❌ Error al escuchar solicitudes: \(error?.localizedDescription ?? "Unknown")")
                    return
                }
                
                let decoder = Firestore.Decoder()
                let requests = documents.compactMap { doc -> DeliveryRequest? in
                    try? decoder.decode(DeliveryRequest.self, from: doc.data())
                }
                
                Task { @MainActor in
                    completion(requests)
                }
            }
    }
}

// MARK: - Custom Errors

enum DeliveryRequestError: LocalizedError, Sendable {
    case requestNotFound
    case invalidRequest
    case updateFailed
    
    var errorDescription: String? {
        switch self {
        case .requestNotFound:
            return "Solicitud no encontrada"
        case .invalidRequest:
            return "Solicitud inválida"
        case .updateFailed:
            return "Error al actualizar solicitud"
        }
    }
}
