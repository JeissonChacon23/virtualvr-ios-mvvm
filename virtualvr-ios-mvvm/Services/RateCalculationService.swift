//
//  RateCalculationService.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 20/11/25.
//

import Foundation
import CoreLocation
import FirebaseFirestore

@MainActor
class RateCalculationService {
    static let shared = RateCalculationService()
    private let db = Firestore.firestore()
    
    private init() {}
    
    // MARK: - Calcular Distancia
    
    func calculateDistance(
        from: CLLocationCoordinate2D,
        to: CLLocationCoordinate2D
    ) -> Double {
        let fromLocation = CLLocation(latitude: from.latitude, longitude: from.longitude)
        let toLocation = CLLocation(latitude: to.latitude, longitude: to.longitude)
        
        let distanceInMeters = fromLocation.distance(from: toLocation)
        let distanceInKm = distanceInMeters / 1000.0
        
        return distanceInKm
    }
    
    // MARK: - Calcular Costo
    
    func calculateCost(
        distance: Double,
        userId: String
    ) async throws -> (cost: Double, rateTableId: String?, isPreferential: Bool) {
        
        print("🔵 Calculando costo para distancia: \(distance) km")
        
        // 1. Obtener el usuario para verificar si es preferencial
        let userDoc = try await db.collection("users").document(userId).getDocument()
        guard let userData = userDoc.data() else {
            throw RateCalculationError.userNotFound
        }
        
        let isPreferential = userData["isPreferential"] as? Bool ?? false
        let rateTableId = userData["rateTableId"] as? String
        
        // 2. Obtener la tabla de tarifas apropiada
        var tableId: String? = nil
        var rates: [RateRange] = []
        
        if isPreferential, let customTableId = rateTableId {
            print("🔵 Usuario preferencial, usando tabla: \(customTableId)")
            let tableDoc = try await db.collection("rateTables").document(customTableId).getDocument()
            
            if let tableData = tableDoc.data(),
               let ratesArray = tableData["rates"] as? [[String: Any]] {
                tableId = customTableId
                rates = parseRates(from: ratesArray)
            } else {
                print("⚠️ Tabla preferencial no encontrada, usando tabla por defecto")
                rates = try await getDefaultRates()
            }
        } else {
            print("🔵 Usuario normal, usando tabla por defecto")
            rates = try await getDefaultRates()
        }
        
        // 3. Buscar el rango apropiado y calcular costo
        guard let range = rates.first(where: { $0.contains(distance: distance) }) else {
            throw RateCalculationError.noRateFound
        }
        
        let cost = range.calculateCost(for: distance)
        
        print("✅ Costo calculado: $\(cost)")
        
        return (cost: cost, rateTableId: tableId, isPreferential: isPreferential)
    }
    
    // MARK: - Obtener Tarifas Por Defecto
    
    private func getDefaultRates() async throws -> [RateRange] {
        let snapshot = try await db.collection("rateTables")
            .whereField("isDefault", isEqualTo: true)
            .whereField("isActive", isEqualTo: true)
            .limit(to: 1)
            .getDocuments()
        
        guard let doc = snapshot.documents.first,
              let ratesArray = doc.data()["rates"] as? [[String: Any]] else {
            print("⚠️ No se encontró tabla por defecto en Firestore, usando valores predeterminados")
            return createDefaultRates()
        }
        
        return parseRates(from: ratesArray)
    }
    
    // MARK: - Parse Rates
    
    private func parseRates(from array: [[String: Any]]) -> [RateRange] {
        return array.compactMap { dict in
            guard let minKm = dict["minKm"] as? Double,
                  let maxKm = dict["maxKm"] as? Double,
                  let basePrice = dict["basePrice"] as? Double,
                  let pricePerKm = dict["pricePerKm"] as? Double else {
                return nil
            }
            return RateRange(minKm: minKm, maxKm: maxKm, basePrice: basePrice, pricePerKm: pricePerKm)
        }
    }
    
    // MARK: - Tarifas Hardcodeadas (Fallback)
    
    private func createDefaultRates() -> [RateRange] {
        return [
            RateRange(minKm: 0.0, maxKm: 2.0, basePrice: 3000, pricePerKm: 0),
            RateRange(minKm: 2.01, maxKm: 5.0, basePrice: 4000, pricePerKm: 500),
            RateRange(minKm: 5.01, maxKm: 10.0, basePrice: 6000, pricePerKm: 800),
            RateRange(minKm: 10.01, maxKm: .infinity, basePrice: 10000, pricePerKm: 1000)
        ]
    }
    
    // MARK: - Formatear Moneda
    
    func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "COP"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "$\(Int(amount))"
    }
}

// MARK: - Custom Errors

enum RateCalculationError: LocalizedError, Sendable {
    case userNotFound
    case noRateFound
    case invalidDistance
    
    var errorDescription: String? {
        switch self {
        case .userNotFound:
            return "Usuario no encontrado"
        case .noRateFound:
            return "No se encontró tarifa para esta distancia"
        case .invalidDistance:
            return "Distancia inválida"
        }
    }
}
