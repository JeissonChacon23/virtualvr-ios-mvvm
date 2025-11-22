//
//  DatePickerField.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 22/11/25.
//

import SwiftUI

struct DatePickerField: View {
    let icon: String
    let title: String
    @Binding var date: Date
    var displayedComponents: DatePickerComponents = [.date]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundColor(.secondary)
                    .frame(width: 20)
                
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            DatePicker(
                "",
                selection: $date,
                displayedComponents: displayedComponents
            )
            .datePickerStyle(.compact)
            .labelsHidden()
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(10)
    }
}

#Preview {
    DatePickerField(
        icon: "calendar",
        title: "Fecha de Nacimiento",
        date: .constant(Date())
    )
    .padding()
}
