//
//  ContentView.swift
//  LightBox
//
//  Created by Changyeol Seo on 5/24/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var volumeManager = VolumeViewModel()
    @State private var selectedColor: LightboxColor? = nil
    
    // 라이트박스로 사용할 컬러 리스트 (원하는 대로 확장 가능)
    let colors: [LightboxColor] = [
        LightboxColor(name: "Pure White (기본)", color: .white),
        LightboxColor(name: "Warm White (3000K)", color: Color(red: 1.0, green: 0.96, blue: 0.89)),
        LightboxColor(name: "Cool White (6500K)", color: Color(red: 0.95, green: 0.97, blue: 1.0)),
        LightboxColor(name: "Red (네거티브 필름 검사용)", color: .red),
        LightboxColor(name: "Green", color: .green),
        LightboxColor(name: "Blue", color: .blue)
    ]
    
    var body: some View {
        NavigationView {
            List(colors, id: \.name) { lightboxColor in
                Button(action: {
                    selectedColor = lightboxColor
                }) {
                    HStack {
                        Circle()
                            .fill(lightboxColor.color)
                            .frame(width: 40, height: 40)
                            .overlay(Circle().stroke(Color.gray, lineWidth: 1))
                        
                        Text(lightboxColor.name)
                            .foregroundColor(.primary)
                            .padding(.leading, 10)
                    }
                }
            }
            .navigationTitle("Lightbox Colors")
        }
        // 아이패드 전체 화면(Full Screen) 스택 스타일 유지
        .navigationViewStyle(.stack)
        // 선택된 컬러가 있으면 전체 화면으로 라이트박스 구동
        .fullScreenCover(item: $selectedColor) { lightboxColor in
            LightboxFullscreenView(lightboxColor: lightboxColor, volumeManager: volumeManager)
        }
    }
}

#Preview {
    ContentView()
}
