//
//  FormSection.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 22/11/25.
//

import SwiftUI

struct FormSection<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(.blue)
                Text(title)
                    .font(.headline)
            }
            
            content
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
}

#Preview {
    FormSection(title: "Información Personal", icon: "person.fill") {
        VStack(spacing: 16) {
            CustomTextField(
                icon: "person",
                placeholder: "Nombre",
                text: .constant("")
            )
            
            CustomTextField(
                icon: "person",
                placeholder: "Apellido",
                text: .constant("")
            )
        }
    }
    .padding()
}
