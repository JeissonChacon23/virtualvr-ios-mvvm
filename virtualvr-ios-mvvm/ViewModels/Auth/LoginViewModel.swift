//
//  LoginViewModel.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 16/11/25.
//

import Foundation
import SwiftUI
import Observation

@MainActor
@Observable
class LoginViewModel {
    var email = ""
    var password = ""
    var isLoading = false
    var showError = false
    var errorMessage = ""
    
    private let authService = AuthService.shared
    
    var isValid: Bool {
        Validators.isValidEmail(email) && Validators.isValidPassword(password)
    }
    
    func login() async {
        guard isValid else {
            errorMessage = "Por favor verifica el correo y la contraseña"
            showError = true
            return
        }
        
        isLoading = true
        
        do {
            _ = try await authService.signIn(email: email, password: password)
            isLoading = false
        } catch let error as AuthError {
            isLoading = false
            errorMessage = error.errorDescription ?? "Error al iniciar sesión"
            showError = true
        } catch {
            isLoading = false
            errorMessage = "Error al iniciar sesión: \(error.localizedDescription)"
            showError = true
        }
    }
    
    func resetPassword() async {
        guard Validators.isValidEmail(email) else {
            errorMessage = "Por favor ingresa un correo válido"
            showError = true
            return
        }
        
        isLoading = true
        
        do {
            try await authService.resetPassword(email: email)
            isLoading = false
            errorMessage = "Te hemos enviado un correo para restablecer tu contraseña"
            showError = true
        } catch let error as AuthError {
            isLoading = false
            errorMessage = error.errorDescription ?? "Error al enviar el correo"
            showError = true
        } catch {
            isLoading = false
            errorMessage = "Error: \(error.localizedDescription)"
            showError = true
        }
    }
}
