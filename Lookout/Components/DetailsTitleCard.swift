//
//  DetailsTitleCard.swift
//  Lookout
//
//  Created by Ethan Present on 11/26/26.
//

import SwiftUI

// shows on the dashboard
struct DetailsTitleCard: View {
    
    let jobRole: String
    // also used to get company logo
    let company: String
    let source: JobSource
    let status: JobStatus
    
    @Binding var isFavorite: Bool
    
    var body: some View {
        VStack(spacing: 15){
            
            HStack{
                CompanyLogo(company: company)
                
                VStack(alignment: .leading){
                    HStack {
                        Text(jobRole)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Button{
                            isFavorite.toggle()
                            // if favorited or not
                        } label: {
                            Image(systemName: isFavorite ? "star.fill" : "star")
                                .font(.title3)
                        }
                        .tint(Color.lookoutAccent)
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
            
            // link left-aligned
            HStack{
                Text("linkedin.com/jobs/view/402188284")
                Spacer()
            }
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    DetailsTitleCard(jobRole: "Associate Product Manager", company: "Google", source: .linkedin, status: .onlineAssessment, isFavorite: .constant(false))
}
