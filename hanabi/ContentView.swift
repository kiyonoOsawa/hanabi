//
//  AnocchiApp.swift
//  Anocchi
//
//  Created by 大澤清乃 on 2025/07/26.
//

import SwiftUI

struct ContentView: View {
    @State private var isCameraPresented = false
    
    var body: some View {
        VStack {
            Button("カメラを起動") {
                isCameraPresented.toggle()
            }
            .font(.title)
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
        }
        .fullScreenCover(isPresented: $isCameraPresented) {
            CameraHostingView()
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
