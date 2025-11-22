//
//  UserRequestsViewModel.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 22/11/25.
//

import Foundation
import FirebaseAuth
import Observation

// MARK: - Request Filter
enum RequestFilter {
    case all
    case pending
    case active
    case completed
    case cancelled
}

// MARK: - ViewModel
@MainActor
@Observable
class UserRequestsViewModel {
    var requests: [DeliveryRequest] = []
    var filteredRequests: [DeliveryRequest] = []
    var isLoading = false
    var showError = false
    var errorMessage = ""
    var selectedFilter: RequestFilter = .all {
        didSet {
            applyFilter()
        }
    }
    
    var pendingCount: Int {
        requests.filter { $0.status == .pending }.count
    }
    
    var activeCount: Int {
        requests.filter { [.accepted, .pickedUp, .inTransit].contains($0.status) }.count
    }
    
    var completedCount: Int {
        requests.filter { [.delivered, .completed].contains($0.status) }.count
    }
    
    var cancelledCount: Int {
        requests.filter { $0.status == .cancelled }.count
    }
    
    func loadRequests() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        isLoading = true
        
        do {
            requests = try await DeliveryRequestService.shared.getUserRequests(userId: userId)
            applyFilter()
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = "Error al cargar solicitudes: \(error.localizedDescription)"
            showError = true
        }
    }
    
    private func applyFilter() {
        switch selectedFilter {
        case .all:
            filteredRequests = requests
        case .pending:
            filteredRequests = requests.filter { $0.status == .pending }
        case .active:
            filteredRequests = requests.filter { [.accepted, .pickedUp, .inTransit].contains($0.status) }
        case .completed:
            filteredRequests = requests.filter { [.delivered, .completed].contains($0.status) }
        case .cancelled:
            filteredRequests = requests.filter { $0.status == .cancelled }
        }
    }
}
