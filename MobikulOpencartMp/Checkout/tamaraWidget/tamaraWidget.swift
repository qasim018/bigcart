//
//  tamaraWidget.swift
//  bigcart
//
//  Created by Reham Ayman on 22/02/2024.
//

import Foundation
import SwiftUI

public struct TamaraProductPageSnippet: View {
    @State private var isOpened: Bool = false
    @Environment(\.layoutDirection) var direction
  
    @State var  amount: Double = 300
    @State var arabic : Bool = false
    
    
    public var body: some View {
    
        
        return ZStack {
            VStack(alignment: .leading) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading) {
                     
                           
                        Text("text")
                           
                        + Text("text1")
                            
                        + Text("Learn More")
                            
                        
                            .underline()
                        
                    }
                    Spacer()
                   // tamara image logo
                    Image("tamara")
                        .resizable()
                        .frame(width: 75 , height: 35)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(Color(.white))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray, lineWidth: 0.5)
            )
            
            .padding(.horizontal, 16)
            .environment(\.layoutDirection, arabic ? .rightToLeft : .leftToRight)
            .onTapGesture {
              print("learnMore")
            }
        }
        .sheet(isPresented: $isOpened, content: {
            VStack {
                Color.red
            }
            
        })
    }
}


