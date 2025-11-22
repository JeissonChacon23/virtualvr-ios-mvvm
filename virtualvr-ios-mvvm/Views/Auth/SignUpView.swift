//
//  SignUpView.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 16/11/25.
//

import SwiftUI

struct SignUpView: View {
    let userType: UserType
    @State private var viewModel: SignUpViewModel
    @Environment(\.dismiss) private var dismiss
    
    init(userType: UserType) {
        self.userType = userType
        _viewModel = State(wrappedValue: SignUpViewModel(userType: userType))
    }
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    headerSection
                    ProgressSection(progress: viewModel.completionProgress)
                    personalInfoSection
                    addressSection
                    
                    if userType == .delivery {
                        personalDataSection
                        vehicleSection
                        licenseSection
                        bankSection
                        preferencesSection
                    }
                    
                    accountSection
                    signUpButton
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert("Error", isPresented: $viewModel.showError) {
            Button("Aceptar", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage)
        }
        .alert(successTitle, isPresented: $viewModel.showSuccess) {
            Button("Aceptar") {
                dismiss()
            }
        } message: {
            Text(successMessage)
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: userType == .user ? "person.badge.plus.fill" : "bicycle.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(userType == .user ? .blue : .green)
            
            Text(headerTitle)
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            Text(headerSubtitle)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding(.vertical)
    }
    
    // MARK: - Personal Info Section
    
    private var personalInfoSection: some View {
        FormSection(title: "Información Personal", icon: "person.fill") {
            VStack(spacing: 16) {
                CustomTextField(
                    icon: "person",
                    placeholder: "Nombre",
                    text: $viewModel.fullName
                )
                
                CustomTextField(
                    icon: "person",
                    placeholder: "Apellido",
                    text: $viewModel.lastName
                )
                
                CustomTextField(
                    icon: "creditcard",
                    placeholder: "Cédula",
                    text: $viewModel.idCard,
                    keyboardType: .numberPad
                )
                
                CustomTextField(
                    icon: "phone",
                    placeholder: "Teléfono",
                    text: $viewModel.phone,
                    keyboardType: .phonePad
                )
            }
        }
    }
    
    // MARK: - Address Section
    
    private var addressSection: some View {
        FormSection(title: "Dirección en Cúcuta", icon: "house.fill") {
            VStack(spacing: 16) {
                CustomTextField(
                    icon: "location",
                    placeholder: "Dirección",
                    text: $viewModel.address
                )
                
                CustomTextField(
                    icon: "mappin.circle",
                    placeholder: "Barrio",
                    text: $viewModel.neighborhood
                )
            }
        }
    }
    
    // MARK: - Personal Data Section (Solo Delivery)
    
    private var personalDataSection: some View {
        FormSection(title: "Datos Personales", icon: "heart.text.square.fill") {
            VStack(spacing: 16) {
                DatePickerField(
                    icon: "calendar",
                    title: "Fecha de Nacimiento",
                    date: $viewModel.birthDate,
                    displayedComponents: .date
                )
                
                CustomTextField(
                    icon: "drop",
                    placeholder: "Tipo de Sangre (ej: O+)",
                    text: $viewModel.bloodType
                )
                
                CustomTextField(
                    icon: "person.2",
                    placeholder: "Contacto de Emergencia - Nombre",
                    text: $viewModel.emergencyContactName
                )
                
                CustomTextField(
                    icon: "phone.circle",
                    placeholder: "Contacto de Emergencia - Teléfono",
                    text: $viewModel.emergencyContactPhone,
                    keyboardType: .phonePad
                )
            }
        }
    }
    
    // MARK: - Vehicle Section (Solo Delivery)
    
    private var vehicleSection: some View {
        FormSection(title: "Información del Vehículo", icon: "car.fill") {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 12) {
                        Image(systemName: "list.bullet")
                            .foregroundColor(.secondary)
                            .frame(width: 20)
                        Text("Tipo de Vehículo")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Picker("", selection: $viewModel.vehicleType) {
                        ForEach(VehicleType.allCases, id: \.self) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(10)
                
                CustomTextField(
                    icon: "number.square",
                    placeholder: "Placa",
                    text: $viewModel.vehiclePlate
                )
                
                CustomTextField(
                    icon: "rectangle.3.group",
                    placeholder: "Marca",
                    text: $viewModel.vehicleBrand
                )
                
                CustomTextField(
                    icon: "car.2",
                    placeholder: "Modelo",
                    text: $viewModel.vehicleModel
                )
                
                CustomTextField(
                    icon: "paintpalette",
                    placeholder: "Color",
                    text: $viewModel.vehicleColor
                )
                
                DatePickerField(
                    icon: "doc.text",
                    title: "Vencimiento SOAT",
                    date: $viewModel.soatExpiryDate,
                    displayedComponents: .date
                )
                
                DatePickerField(
                    icon: "wrench.and.screwdriver",
                    title: "Vencimiento Revisión Técnica",
                    date: $viewModel.technicalReviewExpiryDate,
                    displayedComponents: .date
                )
            }
        }
    }
    
    // MARK: - License Section (Solo Delivery)
    
    private var licenseSection: some View {
        FormSection(title: "Licencia de Conducción", icon: "person.text.rectangle.fill") {
            VStack(spacing: 16) {
                CustomTextField(
                    icon: "number",
                    placeholder: "Número de Licencia",
                    text: $viewModel.drivingLicenseNumber
                )
                
                CustomTextField(
                    icon: "character",
                    placeholder: "Categoría (ej: A1, B1, C1)",
                    text: $viewModel.drivingLicenseCategory
                )
                
                DatePickerField(
                    icon: "calendar.badge.clock",
                    title: "Fecha de Vencimiento",
                    date: $viewModel.drivingLicenseExpiry,
                    displayedComponents: .date
                )
            }
        }
    }
    
    // MARK: - Bank Section (Solo Delivery)
    
    private var bankSection: some View {
        FormSection(title: "Datos Bancarios", icon: "banknote.fill") {
            VStack(spacing: 16) {
                CustomTextField(
                    icon: "building.columns",
                    placeholder: "Nombre del Banco",
                    text: $viewModel.bankName
                )
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 12) {
                        Image(systemName: "list.bullet")
                            .foregroundColor(.secondary)
                            .frame(width: 20)
                        Text("Tipo de Cuenta")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Picker("", selection: $viewModel.accountType) {
                        ForEach(BankAccountType.allCases, id: \.self) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(10)
                
                CustomTextField(
                    icon: "number",
                    placeholder: "Número de Cuenta",
                    text: $viewModel.accountNumber,
                    keyboardType: .numberPad
                )
            }
        }
    }
    
    // MARK: - Preferences Section (Solo Delivery)
    
    private var preferencesSection: some View {
        FormSection(title: "Preferencias de Trabajo", icon: "slider.horizontal.3") {
            VStack(spacing: 16) {
                Toggle(isOn: $viewModel.acceptsMessaging) {
                    Label("Acepto mensajería", systemImage: "envelope.fill")
                }
                
                Toggle(isOn: $viewModel.acceptsErrands) {
                    Label("Acepto mandados", systemImage: "basket.fill")
                }
                
                Toggle(isOn: $viewModel.acceptsTransport) {
                    Label("Acepto transporte de personas", systemImage: "person.2.fill")
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Label("Distancia máxima de entrega (km)", systemImage: "map")
                        .font(.subheadline)
                    
                    HStack {
                        Slider(value: $viewModel.maxDeliveryDistance, in: 1...50, step: 1)
                        Text("\(Int(viewModel.maxDeliveryDistance)) km")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .frame(width: 60)
                    }
                }
            }
        }
    }
    
    // MARK: - Account Section (AL FINAL)
    
    private var accountSection: some View {
        FormSection(title: "Datos de la Cuenta", icon: "key.fill") {
            VStack(spacing: 16) {
                CustomTextField(
                    icon: "envelope",
                    placeholder: "Correo electrónico",
                    text: $viewModel.email,
                    keyboardType: .emailAddress
                )
                
                CustomTextField(
                    icon: "lock",
                    placeholder: "Contraseña (mínimo 6 caracteres)",
                    text: $viewModel.password,
                    isSecure: true
                )
                
                CustomTextField(
                    icon: "lock.fill",
                    placeholder: "Repetir contraseña",
                    text: $viewModel.confirmPassword,
                    isSecure: true
                )
            }
        }
    }
    
    // MARK: - Sign Up Button
    
    private var signUpButton: some View {
        Button {
            Task {
                await viewModel.signUp()
            }
        } label: {
            HStack {
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Image(systemName: "checkmark.circle.fill")
                    Text(buttonTitle)
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(viewModel.isValid ? buttonColor : Color.gray)
            .foregroundColor(.white)
            .cornerRadius(16)
        }
        .disabled(!viewModel.isValid || viewModel.isLoading)
        .padding(.vertical)
    }
    
    // MARK: - Computed Properties
    
    private var headerTitle: String {
        userType == .user ? "Crear Cuenta" : "Regístrate como Domiciliario"
    }
    
    private var headerSubtitle: String {
        userType == .user
            ? "Completa tu información para registrarte"
            : "Completa toda tu información para comenzar a trabajar"
    }
    
    private var buttonTitle: String {
        "Registrarse"
    }
    
    private var buttonColor: Color {
        userType == .user ? .blue : .green
    }
    
    private var successTitle: String {
        "¡Registro Exitoso!"
    }
    
    private var successMessage: String {
        userType == .user
            ? "Tu cuenta ha sido creada exitosamente"
            : "Tu cuenta ha sido creada. Espera la aprobación del administrador"
    }
}

#Preview("Usuario") {
    NavigationStack {
        SignUpView(userType: .user)
    }
}

#Preview("Domiciliario") {
    NavigationStack {
        SignUpView(userType: .delivery)
    }
}
