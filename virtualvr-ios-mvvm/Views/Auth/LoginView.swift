//
//  LoginView.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 16/11/25.
//

import SwiftUI

struct LoginView: View {
    let userType: UserType
    @State private var viewModel = LoginViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var showForgotPassword = false
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 12) {
                        Image(systemName: userType == .user ? "person.circle.fill" : "bicycle.circle.fill")
                            .font(.system(size: 70))
                            .foregroundColor(.blue)
                        
                        Text("Iniciar Sesión")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("como \(userType.displayName)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 40)
                    
                    // Form
                    VStack(spacing: 20) {
                        CustomTextField(
                            icon: "envelope",
                            placeholder: "Correo electrónico",
                            text: $viewModel.email,
                            keyboardType: .emailAddress
                        )
                        
                        CustomTextField(
                            icon: "lock",
                            placeholder: "Contraseña",
                            text: $viewModel.password,
                            isSecure: true
                        )
                        
                        // Forgot Password
                        Button {
                            showForgotPassword = true
                        } label: {
                            Text("¿Olvidaste tu contraseña?")
                                .font(.subheadline)
                                .foregroundColor(.blue)
                        }
                        .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                    .padding(.horizontal, 30)
                    
                    // Login Button
                    Button {
                        Task {
                            await viewModel.login()
                        }
                    } label: {
                        HStack {
                            if viewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Image(systemName: "arrow.right.circle.fill")
                                Text("Iniciar Sesión")
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(viewModel.isValid ? Color.blue : Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(16)
                    }
                    .disabled(!viewModel.isValid || viewModel.isLoading)
                    .padding(.horizontal, 30)
                    
                    Spacer()
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert("Restablecer Contraseña", isPresented: $showForgotPassword) {
            Button("Cancelar", role: .cancel) {}
            Button("Enviar") {
                Task {
                    await viewModel.resetPassword()
                }
            }
        } message: {
            Text("Se enviará un correo a \(viewModel.email) para restablecer tu contraseña")
        }
        .alert(viewModel.errorMessage, isPresented: $viewModel.showError) {
            Button("Aceptar", role: .cancel) {}
        }
    }
}

#Preview("Usuario") {
    NavigationStack {
        LoginView(userType: .user)
    }
}

#Preview("Domiciliario") {
    NavigationStack {
        LoginView(userType: .delivery)
    }
}
