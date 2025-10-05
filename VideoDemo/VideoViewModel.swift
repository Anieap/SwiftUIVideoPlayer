//
//  VideoViewModel.swift
//  VideoDemo
//
//  Created by Anie Parameswaran on 17/09/2025.
//

import UIKit
import Combine
import AVFoundation

// MARK: - VideoVMProtocol

protocol VideoVMProtocol: ObservableObject {
    var player: AVPlayer { get }
    var isPlayerReady: Bool { get }
    var isPlaying: Bool { get }
    var showControls: Bool { get }

    func play()
    func pause()
}

// MARK: - VideoViewModel

class VideoViewModel: VideoVMProtocol {

    @Published private(set) var isPlayerReady = false
    @Published var isPlaying = false
    @Published var showControls = false
    private(set) var player = AVPlayer()
    
    private var cancellables = Set<AnyCancellable>()
    private var playbackObserver: NSObjectProtocol?
    private var readyObserver: NSKeyValueObservation?
 
    init(video: String = "cars") {
        self.configurePlayer()
        self.loadVideo(named: video)
        self.observeAppLifecycle()
    }

    deinit {
        self.cancellables.forEach { $0.cancel() }
        self.removePlaybackObserver()
        self.readyObserver?.invalidate()
        self.readyObserver = nil
    }

    private func configurePlayer() {
        player.automaticallyWaitsToMinimizeStalling = false
        //player.isMuted = true
    }
    private func loadVideo(named name: String) {
        guard let localURL = Bundle.main.url(forResource: name, withExtension: "mp4") else {
            print("Video \(name).mp4 not found.")
            return
        }

        let item = AVPlayerItem(url: localURL)
        self.player.replaceCurrentItem(with: item)
        self.observeReady(item: item)
    }

    private func observeReady(item: AVPlayerItem) {
        self.readyObserver?.invalidate()
        self.readyObserver = item.observe(\.status, options: [.initial, .new]) { [weak self] playerItem, _ in
            guard let self else { return }

            if item.status == .readyToPlay {
                DispatchQueue.main.async {
                    self.isPlayerReady = true
                }
            }
            self.observePlaybackEnd(item: playerItem)
        }
    }

    private func observePlaybackEnd(item: AVPlayerItem) {
        self.removePlaybackObserver()

        self.playbackObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main) { [weak self] _ in
                guard let self else { return }
                self.player.seek(to: .zero)
                self.player.play()
        }
    }

    private func observeAppLifecycle() {
        NotificationCenter.default
            .publisher(for: UIApplication.didEnterBackgroundNotification)
            .sink { [weak self] _ in
                self?.pause()
            }
            .store(in: &self.cancellables)

        NotificationCenter.default
            .publisher(for: UIApplication.didBecomeActiveNotification)
            .sink { [weak self] _ in
                self?.play()
            }
            .store(in: &self.cancellables)
    }
    
    private func removePlaybackObserver() {
        if let observer = playbackObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }
    
    func togglePlayback() {
        self.isPlaying ? self.pause() : self.play()
    }

    func play() {
        self.player.play()
        isPlaying = true
    }

    func pause() {
        self.player.pause()
        isPlaying = false
    }
}
