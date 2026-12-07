//
//  CompanyLogo.swift
//  Lookout
//
//

import SwiftUI

struct CompanyLogo: View {
    let company: String
    
    // the companies we get logos from 
    private static let companyDomains = [
        "apple": "apple.com",
        "google": "google.com",
        "meta": "meta.com",
        "netflix": "netflix.com",
        "amazon": "amazon.com",
        "spotify": "spotify.com",
        "stripe": "stripe.com",
        "airbnb": "airbnb.com",
        "uber": "uber.com",
        "lyft": "lyft.com",
        "microsoft": "microsoft.com"
    ]

    var body: some View {
        if let logoURL {
            AsyncImage(url: logoURL) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFit()
                        .padding(9)
                        .frame(width: 60, height: 60)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay {
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(.systemGray5), lineWidth: 1)
                        }
                        .transition(.opacity)
                } else {
                    initialTile
                }
            }
        } else {
            initialTile
        }
    }

    private var logoURL: URL? {
        let normalizedCompany = company
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        guard let domain = Self.companyDomains[normalizedCompany] else {
            return nil
        }

        return URL(
            string: "https://www.google.com/s2/favicons?sz=128&domain_url=https://\(domain)"
        )
    }

    private var initialTile: some View {
        Text(company.first?.uppercased() ?? "?")
            .frame(width: 60, height: 60)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(AccentTheme.shared.accentColor)
            )
            .foregroundStyle(.white)
            .font(.title2)
            .fontWeight(.semibold)
    }
}
#Preview {
    CompanyLogo(company: "none")
}
