//
//  AnocchiApp.swift
//  Anocchi
//
//  Created by 大澤清乃 on 2025/07/26.
//

import SwiftUI
import AVFoundation

struct CameraHostingView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            // カメラの映像
            CameraViewControllerRepresentable()
                .ignoresSafeArea()
            
            //花火と星空のエフェクト
            NightSkyView()
                .ignoresSafeArea()
            
            VStack {
                HStack {
                    Spacer()
                    Button("終了") {
                        dismiss()
                    }
                    .font(.title2)
                    .foregroundColor(.white)
                }
                Spacer()
            }
            .padding()
        }
    }
}

#Preview {
    CameraHostingView()
}


