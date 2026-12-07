//
//  MaterialsCard.swift
//  Lookout
//
import SwiftUI

// Job materials that you add to the app such as resume
struct MaterialsCard: View {
    
    /// the materials attached to the job
    let materials: [Material]
    
    var onAttatch: (() -> Void)?
    
    var body: some View {
        VStack{
            HStack{
                Text("Materials")
                    .font(.title3)
                    .fontWeight(.semibold)
                Spacer()
                
                Button{
                    onAttatch?()
                } label: {
                    Image(systemName: "plus")
                    Text("Attach")
                }
                .font(.headline)
                .tint(Color.lookoutAccent)
                
                
            }
            .font(.title3)
            .fontWeight(.medium)
            
            ForEach(materials, id: \.id){mat in
                HStack(){
                    // icon
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.quaternary)
                        .aspectRatio(1, contentMode: .fit)
                        .frame(width: 50)
                    
                    // Text
                    VStack(alignment: .leading){
                        Text(mat.title)
                            .fontWeight(.semibold)
                        HStack{
                            Text(mat.type.rawValue)
                            Text("•")
                            Text("uploaded \(mat.uploadedDate)")
                        }
                        .foregroundStyle(.secondary)
                        .fontWeight(.medium)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    MaterialsCard(materials: ViewModel.shared.uploadedMaterials)
        .padding()
}
