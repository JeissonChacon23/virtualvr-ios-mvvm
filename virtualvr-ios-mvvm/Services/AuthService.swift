//
//  AuthService.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 16/11/25.
//

import Foundation
import FirebaseAuth
import Combine

enum UserType: String, Codable, Sendable {
    case user = "user"
    case delivery = "delivery"
    case shop = "shop"
    
    var displayName: String {
        switch self {
        case .user: return "Usuario"
        case .delivery: return "Domiciliario"
        case .shop: return "Comercio"
        }
    }
}

enum AuthError: LocalizedError, Sendable {
    case emailAlreadyInUse
    case weakPassword
    case invalidEmail
    case userNotFound
    case wrongPassword
    case networkError
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .emailAlreadyInUse:
            return "Este correo ya está registrado"
        case .weakPassword:
            return "La contraseña debe tener al menos 6 caracteres"
        case .invalidEmail:
            return "El correo electrónico no es válido"
        case .userNotFound:
            return "Usuario no encontrado"
        case .wrongPassword:
            return "Contraseña incorrecta"
        case .networkError:
            return "Error de conexión. Verifica tu internet"
        case .unknown(let message):
            return message
        }
    }
}

@MainActor
@Observable
class AuthService {
    static let shared = AuthService()
    
    var currentUser: FirebaseAuth.User?
    var userType: UserType?
    var isAuthenticated = false
    
    // ✅ SOLUCIÓN: mantener nonisolated(unsafe) porque ES necesario
    // La advertencia del compilador está equivocada en este caso
    nonisolated(unsafe) private var handle: AuthStateDidChangeListenerHandle?
    
    private init() {
        setupAuthListener()
    }
    
    private func setupAuthListener() {
        handle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                self?.currentUser = user
                self?.isAuthenticated = user != nil
            }
        }
    }
    
    // MARK: - Sign Up
    
    func signUp(email: String, password: String, userType: UserType) async throws -> String {
        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            self.userType = userType
            return result.user.uid
        } catch let error as NSError {
            throw mapAuthError(error)
        }
    }
    
    // MARK: - Sign In
    
    func signIn(email: String, password: String) async throws -> String {
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            return result.user.uid
        } catch let error as NSError {
            throw mapAuthError(error)
        }
    }
    
    // MARK: - Sign Out
    
    func signOut() throws {
        try Auth.auth().signOut()
        self.currentUser = nil
        self.userType = nil
        self.isAuthenticated = false
    }
    
    // MARK: - Password Reset
    
    func resetPassword(email: String) async throws {
        do {
            try await Auth.auth().sendPasswordReset(withEmail: email)
        } catch let error as NSError {
            throw mapAuthError(error)
        }
    }
    
    // MARK: - Delete Account
    
    func deleteAccount() async throws {
        guard let user = currentUser else {
            throw AuthError.userNotFound
        }
        
        try await user.delete()
        self.currentUser = nil
        self.userType = nil
        self.isAuthenticated = false
    }
    
    // MARK: - Helper Methods
    
    private func mapAuthError(_ error: NSError) -> AuthError {
        guard let errorCode = AuthErrorCode(_bridgedNSError: error) else {
            return .unknown(error.localizedDescription)
        }
        
        switch errorCode.code {
        case .emailAlreadyInUse:
            return .emailAlreadyInUse
        case .weakPassword:
            return .weakPassword
        case .invalidEmail:
            return .invalidEmail
        case .userNotFound:
            return .userNotFound
        case .wrongPassword:
            return .wrongPassword
        case .networkError:
            return .networkError
        default:
            return .unknown(error.localizedDescription)
        }
    }
    
    deinit {
        if let handle = handle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }
}
