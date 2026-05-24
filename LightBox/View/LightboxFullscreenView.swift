//
//  LightboxFullscreenView.swift
//  LightBox
//
//  Created by Changyeol Seo on 5/24/26.
//

import SwiftUI
struct LightboxFullscreenView: View {
    let lightboxColor: LightboxColor
    @ObservedObject var volumeManager: VolumeViewModel
    @Environment(\.dismiss) var dismiss
    
    @GestureState private var isDetectingLongPress = false
    @State private var completedLongPress = false
    
    var body: some View {
        ZStack {
            // 배경 블랙
            Color.black
                .ignoresSafeArea()
            
            // 라이트박스 솔리드 컬러
            lightboxColor.color
                .opacity(volumeManager.opacity)
                .ignoresSafeArea()
            
            // 상단 컨트롤 및 하단 상태 레이어
            VStack {
                HStack {
                    // 길게 눌러 닫기 버튼
                    VStack(alignment: .leading, spacing: 4) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 32))
                            .scaleEffect(isDetectingLongPress ? 0.8 : 1.0)
                            .foregroundColor(isDetectingLongPress ? .white : .gray)
                            .opacity(isDetectingLongPress ? 1.0 : 0.6)
                            .animation(.easeOut(duration: 0.2), value: isDetectingLongPress)
                        
                        if isDetectingLongPress {
                            Text("유지하여 닫기...")
                                .font(.caption2)
                                .foregroundColor(.white)
                                .transition(.opacity)
                                .padding()
                                .background {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(.black.opacity(0.75))
                                }
                        }
                    }
                    .padding()
                    .gesture(
                        LongPressGesture(minimumDuration: 1.5)
                            .updating($isDetectingLongPress) { currentState, gestureState, transaction in
                                gestureState = currentState
                            }
                            .onEnded { finished in
                                self.completedLongPress = finished
                                if finished {
                                    dismiss()
                                }
                            }
                    )
                    
                    Spacer()
                }
                
                Spacer()
                
                // 조절 중일 때만 하단에 부드럽게 나타나는 밝기 인디케이터 HUD
                if volumeManager.isAdjusting {
                    Text("Brightness: \(Int(volumeManager.opacity * 100))%")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 18)
                        .background(
                            Capsule()
                                .fill(Color.black.opacity(0.65))
                                .shadow(radius: 4)
                        )
                        // 내타나고 사라질 때 스케일 및 페이드 효과 적용
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .padding(.bottom, 30)
                }
            }
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
    }
}
