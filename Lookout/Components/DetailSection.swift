//
//  DetailSection.swift
//  Lookout
//

import SwiftUI

struct DetailSection<Content: View>: View{
    
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View{
        ZStack{
            content
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .stroke(.gray, lineWidth: 1)
        )
        
    }
}
