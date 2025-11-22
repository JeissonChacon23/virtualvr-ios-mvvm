//
//  RateTable.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 20/11/25.
//

import Foundation
import FirebaseFirestore

// MARK: - Rate Range

struct RateRange: Codable, Identifiable, Sendable {
    var id: String = UUID().uuidString
    var minKm: Double
    var maxKm: Double
    var basePrice: Double
    var pricePerKm: Double
    
    enum CodingKeys: String, CodingKey {
        case id
        case minKm
        case maxKm
        case basePrice
        case pricePerKm
    }
    
    init(minKm: Double, maxKm: Double, basePrice: Double, pricePerKm: Double) {
        self.minKm = minKm
        self.maxKm = maxKm
        self.basePrice = basePrice
        self.pricePerKm = pricePerKm
    }
    
    // Verificar si una distancia está en este rango
    func contains(distance: Double) -> Bool {
        distance >= minKm && distance <= maxKm
    }
    
    // Calcular costo para una distancia específica
    func calculateCost(for distance: Double) -> Double {
        guard contains(distance: distance) else { return 0 }
        return basePrice + (pricePerKm * distance)
    }
    
    // Formato para mostrar en UI
    var displayRange: String {
        if maxKm == .infinity {
            return "Desde \(String(format: "%.1f", minKm)) km"
        } else {
            return "\(String(format: "%.1f", minKm)) - \(String(format: "%.1f", maxKm)) km"
        }
    }
    
    var formattedBasePrice: String {
        formatCurrency(basePrice)
    }
    
    var formattedPricePerKm: String {
        formatCurrency(pricePerKm)
    }
    
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "COP"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "$\(Int(amount))"
    }
}

// MARK: - Rate Table

struct RateTable: Codable, Identifiable, Sendable {
    @DocumentID var id: String?
    
    var name: String
    var description: String?
    var isDefault: Bool
    var isActive: Bool
    var rates: [RateRange]
    
    // Auditoría
    var createdAt: Date
    var updatedAt: Date
    var createdBy: String?
    
    // Clientes asignados (opcional, para referencia rápida)
    var assignedClientsCount: Int = 0
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case isDefault
        case isActive
        case rates
        case createdAt
        case updatedAt
        case createdBy
        case assignedClientsCount
    }
    
    init() {
        self.name = ""
        self.isDefault = false
        self.isActive = true
        self.rates = []
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    init(name: String, isDefault: Bool = false, rates: [RateRange] = []) {
        self.name = name
        self.isDefault = isDefault
        self.isActive = true
        self.rates = rates
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    // Constructor desde Firestore
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        _id = try container.decodeIfPresent(DocumentID<String>.self, forKey: .id) ?? DocumentID(wrappedValue: nil)
        
        name = try container.decode(String.self, forKey: .name)
        description = try container.decodeIfPresent(String.self, forKey: .description)
        isDefault = try container.decode(Bool.self, forKey: .isDefault)
        isActive = try container.decodeIfPresent(Bool.self, forKey: .isActive) ?? true
        rates = try container.decode([RateRange].self, forKey: .rates)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        createdBy = try container.decodeIfPresent(String.self, forKey: .createdBy)
        assignedClientsCount = try container.decodeIfPresent(Int.self, forKey: .assignedClientsCount) ?? 0
    }
}

// MARK: - Computed Properties & Methods

extension RateTable {
    func calculateCost(for distance: Double) -> Double? {
        guard let range = rates.first(where: { $0.contains(distance: distance) }) else {
            return nil
        }
        return range.calculateCost(for: distance)
    }
    
    func getRangeFor(distance: Double) -> RateRange? {
        rates.first(where: { $0.contains(distance: distance) })
    }
    
    var isComplete: Bool {
        !rates.isEmpty
    }
    
    var sortedRates: [RateRange] {
        rates.sorted { $0.minKm < $1.minKm }
    }
    
    var minimumPrice: Double? {
        sortedRates.first?.basePrice
    }
    
    var tableType: String {
        isDefault ? "Tarifa Estándar" : "Tarifa Preferencial"
    }
    
    var badgeColor: String {
        isDefault ? "blue" : "purple"
    }
}

// MARK: - Tabla por Defecto

extension RateTable {
    static func createDefaultTable() -> RateTable {
        var table = RateTable(name: "Tarifa Estándar Cúcuta", isDefault: true)
        table.description = "Tabla de tarifas por defecto para todos los clientes"
        
        table.rates = [
            RateRange(minKm: 0.0, maxKm: 2.0, basePrice: 3000, pricePerKm: 0),
            RateRange(minKm: 2.01, maxKm: 5.0, basePrice: 4000, pricePerKm: 500),
            RateRange(minKm: 5.01, maxKm: 10.0, basePrice: 6000, pricePerKm: 800),
            RateRange(minKm: 10.01, maxKm: .infinity, basePrice: 10000, pricePerKm: 1000)
        ]
        
        return table
    }
    
    static func createVIPTable() -> RateTable {
        var table = RateTable(name: "Tarifa VIP", isDefault: false)
        table.description = "Tabla de tarifas especiales para clientes preferenciales"
        
        table.rates = [
            RateRange(minKm: 0.0, maxKm: 2.0, basePrice: 2400, pricePerKm: 0),
            RateRange(minKm: 2.01, maxKm: 5.0, basePrice: 3200, pricePerKm: 400),
            RateRange(minKm: 5.01, maxKm: 10.0, basePrice: 4800, pricePerKm: 640),
            RateRange(minKm: 10.01, maxKm: .infinity, basePrice: 8000, pricePerKm: 800)
        ]
        
        return table
    }
}

// MARK: - Helper para conversión a Dictionary (para Firestore)

extension RateTable {
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "name": name,
            "isDefault": isDefault,
            "isActive": isActive,
            "rates": rates.map { rate in
                [
                    "id": rate.id,
                    "minKm": rate.minKm,
                    "maxKm": rate.maxKm,
                    "basePrice": rate.basePrice,
                    "pricePerKm": rate.pricePerKm
                ]
            },
            "createdAt": Timestamp(date: createdAt),
            "updatedAt": Timestamp(date: updatedAt),
            "assignedClientsCount": assignedClientsCount
        ]
        
        if let description = description {
            dict["description"] = description
        }
        if let createdBy = createdBy {
            dict["createdBy"] = createdBy
        }
        
        return dict
    }
}
