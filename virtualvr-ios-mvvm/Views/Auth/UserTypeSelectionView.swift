//
//  UserTypeSelectionView.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 16/11/25.
//

import SwiftUI

struct UserTypeSelectionView: View {
    @State private var selectedType: UserType?
    @State private var showLogin = false
    @State private var showSignUp = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient con efecto Liquid Glass
                LinearGradient(
                    colors: [Color.blue.opacity(0.6), Color.purple.opacity(0.6)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 40) {
                    // Header
                    VStack(spacing: 12) {
                        Image(systemName: "bicycle.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.white)
                        
                        Text("VirtualVR")
                            .font(.system(size: 42, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Elige cómo quieres continuar")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .padding(.top, 60)
                    
                    // User Type Cards
                    VStack(spacing: 20) {
                        UserTypeCard(
                            icon: "person.fill",
                            title: "Soy Usuario",
                            description: "Solicita domicilios y servicios",
                            color: .blue,
                            isSelected: selectedType == .user
                        ) {
                            selectedType = .user
                        }
                        
                        UserTypeCard(
                            icon: "bicycle",
                            title: "Soy Domiciliario",
                            description: "Realiza entregas y gana dinero",
                            color: .green,
                            isSelected: selectedType == .delivery
                        ) {
                            selectedType = .delivery
                        }
                    }
                    .padding(.horizontal, 30)
                    
                    Spacer()
                    
                    // Action Buttons
                    if selectedType != nil {
                        VStack(spacing: 16) {
                            Button {
                                showLogin = true
                            } label: {
                                HStack {
                                    Image(systemName: "arrow.right.circle.fill")
                                    Text("Iniciar Sesión")
                                        .fontWeight(.semibold)
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(.ultraThinMaterial)
                                .foregroundColor(.blue)
                                .cornerRadius(16)
                            }
                            
                            Button {
                                showSignUp = true
                            } label: {
                                HStack {
                                    Image(systemName: "person.badge.plus.fill")
                                    Text("Registrarse")
                                        .fontWeight(.semibold)
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color.white.opacity(0.2))
                                .foregroundColor(.white)
                                .cornerRadius(16)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.white, lineWidth: 2)
                                )
                            }
                        }
                        .padding(.horizontal, 30)
                        .padding(.bottom, 40)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            }
            .navigationDestination(isPresented: $showLogin) {
                if let type = selectedType {
                    LoginView(userType: type)
                }
            }
            .navigationDestination(isPresented: $showSignUp) {
                if let type = selectedType {
                    SignUpView(userType: type)
                }
            }
        }
        .animation(.spring(), value: selectedType)
    }
}

// MARK: - User Type Card

struct UserTypeCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 20) {
                // Icon
                Image(systemName: icon)
                    .font(.system(size: 40))
                    .foregroundColor(isSelected ? .white : color)
                    .frame(width: 70, height: 70)
                    .background(
                        Group {
                            if isSelected {
                                color
                            } else {
                                Color.white.opacity(0.15)
                            }
                        }
                    )
                    .cornerRadius(16)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(isSelected ? .white : .primary)
                    
                    Text(description)
                        .font(.subheadline)
                        .foregroundColor(isSelected ? .white.opacity(0.9) : .secondary)
                }
                
                Spacer()
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(isSelected ? .white : .gray.opacity(0.3))
            }
            .padding(20)
            .background(
                Group {
                    if isSelected {
                        color.opacity(0.3)
                    } else {
                        Color.white.opacity(0.1)
                    }
                }
            )
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isSelected ? Color.white : Color.clear, lineWidth: 2)
            )
            .shadow(
                color: isSelected ? color.opacity(0.3) : .black.opacity(0.1),
                radius: isSelected ? 15 : 5,
                x: 0,
                y: isSelected ? 8 : 2
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    UserTypeSelectionView()
}
