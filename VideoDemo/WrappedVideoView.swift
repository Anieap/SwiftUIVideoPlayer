//
//  WrappedVideoView.swift
//  VideoDemo
//
//  Created by Anie Parameswaran on 04/10/2025.
//

import SwiftUI
import AVKit

struct WrappedVideoView: UIViewRepresentable {
    let player: AVPlayer
    
    func makeUIView(context: Context) -> PlayerView {
        return PlayerView(player: player)
    }
    
    func updateUIView(_ uiView: PlayerView, context: Context) {
        uiView.updatePlayer(player)
    }
}

extension WrappedVideoView {
    final class PlayerView: UIView {
        private var playerLayer: AVPlayerLayer?
        
        init(player: AVPlayer) {
            super.init(frame: .zero)
            setupPlayer(player)
        }
        
        func updatePlayer(_ player: AVPlayer) {
            playerLayer?.player = player
        }
        
        private func setupPlayer(_ player: AVPlayer) {
            let layer = AVPlayerLayer(player: player)
            layer.videoGravity = .resizeAspectFill
            self.layer.addSublayer(layer)
            self.playerLayer = layer
        }
        
        override func layoutSubviews() {
            super.layoutSubviews()
            playerLayer?.frame = bounds
        }
        
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }
    }
}

