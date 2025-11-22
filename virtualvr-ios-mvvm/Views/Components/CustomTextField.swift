//
//  CustomTextField.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 16/11/25.
//

import SwiftUI

struct CustomTextField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.secondary)
                .frame(width: 20)
            
            if isSecure {
                SecureField(placeholder, text: $text)
            } else {
                TextField(placeholder, text: $text)
                    .keyboardType(keyboardType)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(10)
    }
}

#Preview {
    VStack(spacing: 16) {
        CustomTextField(
            icon: "envelope",
            placeholder: "Correo electrónico",
            text: .constant("")
        )
        
        CustomTextField(
            icon: "lock",
            placeholder: "Contraseña",
            text: .constant(""),
            isSecure: true
        )
        
        CustomTextField(
            icon: "phone",
            placeholder: "Teléfono",
            text: .constant(""),
            keyboardType: .phonePad
        )
    }
    .padding()
}
