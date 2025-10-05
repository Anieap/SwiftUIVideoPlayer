//
//  VideoView.swift
//  VideoDemo
//
//  Created by Anie Parameswaran on 04/10/2025.
//

import AVKit
import SwiftUI

// MARK: - VideoView

struct VideoView: View {
    @StateObject var viewModel = VideoViewModel()

    var body: some View {
        ZStack {
            self.videoPlayer
            self.playButton
        }
        .frame(height: 300)
        .onAppear {
            self.viewModel.play()
            self.viewModel.showControls = false
        }
    }
    
    private var videoPlayer: some View {
        WrappedVideoView(player: self.viewModel.player)
            .onTapGesture {
                withAnimation {
                    self.viewModel.showControls.toggle()
                }
            }
    }
    
    @ViewBuilder
    private var playButton: some View {
        if self.viewModel.showControls {
            Button(action: { self.viewModel.togglePlayback() }) {
                Image(systemName: viewModel.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.white)
                    .opacity(0.8)
            }
        }
    }
}
