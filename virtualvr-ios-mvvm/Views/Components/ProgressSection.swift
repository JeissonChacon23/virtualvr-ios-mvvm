//
//  ProgressSection.swift
//  virtualvr-ios-mvvm
//
//  Created by Jeisson Chacon on 16/11/25.
//

import SwiftUI

struct ProgressSection: View {
    let progress: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Progreso del Registro")
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                Text("\(Int(progress * 100))%")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
            }
            
            ProgressView(value: progress)
                .tint(.blue)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
}

#Preview {
    VStack(spacing: 20) {
        ProgressSection(progress: 0.25)
        ProgressSection(progress: 0.50)
        ProgressSection(progress: 0.75)
        ProgressSection(progress: 1.0)
    }
    .padding()
}
