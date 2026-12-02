//
//  DetailsTitleCard.swift
//  Lookout
//
//  Created by Ethan Present on 11/26/26.
//

import SwiftUI

struct DetailsTitleCard: View {
    
    let jobRole: String
    let company: String
    let source: JobSource
    let status: JobStatus
    
    @Binding var isFavorite: Bool
    
    var body: some View {
        VStack(spacing: 15){
            
            HStack{
                Text(jobRole.first?.uppercased() ?? "?")
                    .frame(width: 70, height: 70)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.black)
                    )
                    .foregroundStyle(.white)
                    .font(.title)
                    .fontWeight(.semibold)
                
                VStack(alignment: .leading){
                    HStack {
                        Text(jobRole)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Button{
                            isFavorite.toggle()
                        } label: {
                            Image(systemName: isFavorite ? "star.fill" : "star")
                                .font(.title3)
                        }
                        .tint(.primary)
                    }
                    Text("\(company) • \(source.label)")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .fontWeight(.medium)
                }
                Spacer()
            }
            
            HStack{
                Chip(
                    text: status.label,
                    chipType: .gray,
                    horizontalPadding: 12,
                    verticalPadding: 8)
                .fontWeight(.bold)
                .lineLimit(1)
                Text("Updated 2 days ago")
                    .foregroundStyle(.secondary)
                    .minimumScaleFactor(0.9)
                Spacer()
            }
            
            HStack{
                Text("linkedin.com/jobs/view/402188284")
                Spacer()
            }
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    DetailsTitleCard(jobRole: "Assoicate Product Manager", company: "Google", source: .linkedin, status: .onlineAssesment, isFavorite: .constant(false))
}
