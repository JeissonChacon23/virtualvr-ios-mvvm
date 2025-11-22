//
//  EditDeliveryProfileView.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 16/11/25.
//

import SwiftUI
import Combine
import FirebaseFirestore

struct EditDeliveryProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: EditDeliveryProfileViewModel
    
    init(delivery: Delivery) {
        _viewModel = State(wrappedValue: EditDeliveryProfileViewModel(delivery: delivery))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        headerSection
                        progressSection
                        personalInfoSection
                        addressSection
                        personalDataSection
                        vehicleSection
                        licenseSection
                        bankSection
                        preferencesSection
                        saveButton
                    }
                    .padding()
                }
            }
            .navigationTitle("Editar Perfil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("Aceptar", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage)
            }
            .alert("Éxito", isPresented: $viewModel.showSuccess) {
                Button("Aceptar") {
                    dismiss()
                }
            } message: {
                Text("Tu perfil ha sido actualizado exitosamente")
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("Edita tu información")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Actualiza tus datos de domiciliario")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding(.vertical)
    }
    
    // MARK: - Progress Section
    
    private var progressSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Progreso")
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                Text("\(Int(viewModel.completionProgress * 100))%")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
            }
            
            ProgressView(value: viewModel.completionProgress)
                .tint(.blue)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    // MARK: - Personal Info Section
    
    private var personalInfoSection: some View {
        FormSection(title: "Información Personal", icon: "person.fill") {
            VStack(spacing: 16) {
                CustomTextField(
                    icon: "person",
                    placeholder: "Nombre",
                    text: $viewModel.profile.firstName
                )
                
                CustomTextField(
                    icon: "person",
                    placeholder: "Apellido",
                    text: $viewModel.profile.lastName
                )
                
                CustomTextField(
                    icon: "creditcard",
                    placeholder: "Cédula",
                    text: $viewModel.profile.idCard,
                    keyboardType: .numberPad
                )
                
                CustomTextField(
                    icon: "phone",
                    placeholder: "Teléfono",
                    text: $viewModel.profile.phone,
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
                    text: $viewModel.profile.address
                )
                
                CustomTextField(
                    icon: "mappin.circle",
                    placeholder: "Barrio",
                    text: $viewModel.profile.neighborhood
                )
            }
        }
    }
    
    // MARK: - Personal Data Section
    
    private var personalDataSection: some View {
        FormSection(title: "Datos Personales", icon: "heart.text.square.fill") {
            VStack(spacing: 16) {
                DatePickerField(
                    icon: "calendar",
                    title: "Fecha de Nacimiento",
                    date: $viewModel.profile.birthDate,
                    displayedComponents: .date
                )
                
                CustomTextField(
                    icon: "drop",
                    placeholder: "Tipo de Sangre (ej: O+)",
                    text: $viewModel.profile.bloodType
                )
                
                CustomTextField(
                    icon: "person.2",
                    placeholder: "Contacto de Emergencia - Nombre",
                    text: $viewModel.profile.emergencyContactName
                )
                
                CustomTextField(
                    icon: "phone.circle",
                    placeholder: "Contacto de Emergencia - Teléfono",
                    text: $viewModel.profile.emergencyContactPhone,
                    keyboardType: .phonePad
                )
            }
        }
    }
    
    // MARK: - Vehicle Section
    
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
                    
                    Picker("", selection: $viewModel.profile.vehicleType) {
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
                    text: $viewModel.profile.vehiclePlate
                )
                
                CustomTextField(
                    icon: "rectangle.3.group",
                    placeholder: "Marca",
                    text: $viewModel.profile.vehicleBrand
                )
                
                CustomTextField(
                    icon: "car.2",
                    placeholder: "Modelo",
                    text: $viewModel.profile.vehicleModel
                )
                
                CustomTextField(
                    icon: "paintpalette",
                    placeholder: "Color",
                    text: $viewModel.profile.vehicleColor
                )
                
                DatePickerField(
                    icon: "doc.text",
                    title: "Vencimiento SOAT",
                    date: Binding(
                        get: { viewModel.profile.soatExpiryDate ?? Date() },
                        set: { viewModel.profile.soatExpiryDate = $0 }
                    ),
                    displayedComponents: .date
                )
                
                DatePickerField(
                    icon: "wrench.and.screwdriver",
                    title: "Vencimiento Revisión Técnica",
                    date: Binding(
                        get: { viewModel.profile.technicalReviewExpiryDate ?? Date() },
                        set: { viewModel.profile.technicalReviewExpiryDate = $0 }
                    ),
                    displayedComponents: .date
                )
            }
        }
    }
    
    // MARK: - License Section
    
    private var licenseSection: some View {
        FormSection(title: "Licencia de Conducción", icon: "person.text.rectangle.fill") {
            VStack(spacing: 16) {
                CustomTextField(
                    icon: "number",
                    placeholder: "Número de Licencia",
                    text: $viewModel.profile.drivingLicenseNumber
                )
                
                CustomTextField(
                    icon: "character",
                    placeholder: "Categoría (ej: A1, B1, C1)",
                    text: $viewModel.profile.drivingLicenseCategory
                )
                
                DatePickerField(
                    icon: "calendar.badge.clock",
                    title: "Fecha de Vencimiento",
                    date: Binding(
                        get: { viewModel.profile.drivingLicenseExpiry ?? Date() },
                        set: { viewModel.profile.drivingLicenseExpiry = $0 }
                    ),
                    displayedComponents: .date
                )
            }
        }
    }
    
    // MARK: - Bank Section
    
    private var bankSection: some View {
        FormSection(title: "Datos Bancarios", icon: "banknote.fill") {
            VStack(spacing: 16) {
                CustomTextField(
                    icon: "building.columns",
                    placeholder: "Nombre del Banco",
                    text: $viewModel.profile.bankName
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
                    
                    Picker("", selection: $viewModel.profile.accountType) {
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
                    text: $viewModel.profile.accountNumber,
                    keyboardType: .numberPad
                )
            }
        }
    }
    
    // MARK: - Preferences Section
    
    private var preferencesSection: some View {
        FormSection(title: "Preferencias de Trabajo", icon: "slider.horizontal.3") {
            VStack(spacing: 16) {
                Toggle(isOn: $viewModel.profile.acceptsMessaging) {
                    Label("Acepto mensajería", systemImage: "envelope.fill")
                }
                
                Toggle(isOn: $viewModel.profile.acceptsErrands) {
                    Label("Acepto mandados", systemImage: "basket.fill")
                }
                
                Toggle(isOn: $viewModel.profile.acceptsTransport) {
                    Label("Acepto transporte de personas", systemImage: "person.2.fill")
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Label("Distancia máxima de entrega (km)", systemImage: "map")
                        .font(.subheadline)
                    
                    HStack {
                        Slider(value: $viewModel.profile.maxDeliveryDistance, in: 1...50, step: 1)
                        Text("\(Int(viewModel.profile.maxDeliveryDistance)) km")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .frame(width: 60)
                    }
                }
            }
        }
    }
    
    // MARK: - Save Button
    
    private var saveButton: some View {
        Button(action: {
            viewModel.saveProfile()
        }) {
            HStack {
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Guardar Cambios")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(viewModel.canSave ? Color.blue : Color.gray)
            .foregroundColor(.white)
            .cornerRadius(16)
        }
        .disabled(!viewModel.canSave || viewModel.isLoading)
        .padding(.vertical)
    }
}

#Preview {
    EditDeliveryProfileView(delivery: Delivery())
}
