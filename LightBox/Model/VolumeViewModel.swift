//
//  VolumeViewModel.swift
//  LightBox
//
//  Created by Changyeol Seo on 5/24/26.
//

import Foundation
import AVFoundation
import MediaPlayer
import Combine
import SwiftUI

class VolumeViewModel: ObservableObject {
    @Published var opacity: Double = 1.0
    @Published var isAdjusting: Bool = false // 현재 밝기를 조절 중인지 여부
    
    private var cancellables = Set<AnyCancellable>()
    private let session = AVAudioSession.sharedInstance()
    private var lastVolume: Float = 0.5
    private var isResettingVolume = false
    private var volumeSlider: UISlider?
    
    // 디바운스/타이머를 위한 작업 항목
    private var hideWorkItem: DispatchWorkItem?

    init() {
        setupVolumeView()
        setupAudioSession()
        observeVolumeChanges()
    }
    
    private func setupVolumeView() {
        let volumeView = MPVolumeView(frame: CGRect(x: -100, y: -100, width: 1, height: 1))
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.addSubview(volumeView)
        }
        
        self.volumeSlider = volumeView.subviews.first(where: { $0 is UISlider }) as? UISlider
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.resetSystemVolume()
        }
    }
    
    private func setupAudioSession() {
        do {
            try session.setCategory(.ambient, mode: .default, options: [])
            try session.setActive(true)
        } catch {
            print("Audio Session 설정 실패: \(error)")
        }
    }
    
    private func observeVolumeChanges() {
        session.publisher(for: \.outputVolume)
            .sink { [weak self] newVolume in
                guard let self = self else { return }
                if self.isResettingVolume { return }
                
                let delta = newVolume - self.lastVolume
                
                if delta > 0 {
                    self.opacity = min(self.opacity + 0.05, 1.0)
                    self.triggerAdjustingState() // 조절 상태 활성화
                } else if delta < 0 {
                    self.opacity = max(self.opacity - 0.05, 0.05)
                    self.triggerAdjustingState() // 조절 상태 활성화
                }
                
                self.resetSystemVolume()
            }
            .store(in: &cancellables)
    }
    
    // 밝기 변경 시 인디케이터를 켜고 1.5초 뒤에 끄는 타이머 로직
    private func triggerAdjustingState() {
        // 기존에 예약된 타이머가 있다면 취소 (연속 누름 대응)
        hideWorkItem?.cancel()
        
        // 인디케이터 표시
        if !isAdjusting {
            withAnimation(.easeInOut(duration: 0.2)) {
                self.isAdjusting = true
            }
        }
        
        // 1.5초 후에 다시 숨기도록 예약
        let workItem = DispatchWorkItem { [weak self] in
            withAnimation(.easeInOut(duration: 0.3)) {
                self?.isAdjusting = false
            }
        }
        
        hideWorkItem = workItem
        DispatchQueue.main.mainAsync(after: 1.5, execute: workItem)
    }
    
    private func resetSystemVolume() {
        isResettingVolume = true
        volumeSlider?.value = 0.5
        lastVolume = 0.5
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            self.isResettingVolume = false
        }
    }
}

// 헬퍼 확장
extension DispatchQueue {
    func mainAsync(after seconds: Double, execute: DispatchWorkItem) {
        self.asyncAfter(deadline: .now() + seconds, execute: execute)
    }
}
