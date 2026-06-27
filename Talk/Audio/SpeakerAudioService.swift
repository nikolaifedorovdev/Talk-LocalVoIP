//
//  SpeakerAudioService.swift
//  Talk
//
//  Created by Федоров Николай on 23.06.2026.
//

import AVFoundation

protocol SpeakerAudioServiceProtocol {
	func attach()
	func play(_ buffer: AVAudioPCMBuffer)
	func stop()
}

final class SpeakerAudioService: SpeakerAudioServiceProtocol {
	
	// MARK: - Private proSperties
	
	private let engine = AVAudioEngine()
	private let playerNode = AVAudioPlayerNode()
	
	private var isAttached = false
	private var isConnected = false
	
	// MARK: - Functions
	
	func attach() {
		guard !isAttached else { return }
		
		engine.attach(playerNode)
		isAttached = true
	}
	
	func play(_ buffer: AVAudioPCMBuffer) {
		guard isAttached else { return }
		
		if !isConnected {
			engine.connect(playerNode, to: engine.mainMixerNode, format: buffer.format)
			
			do {
				try engine.start()
				playerNode.play()
			} catch {
				Log.audio.error("Speaker start failed: \(error)")
				return
			}
			isConnected = true
		}
		
		playerNode.scheduleBuffer(buffer)
	}
	
	func stop() {
		guard isAttached else { return }
		
		playerNode.stop()
		engine.stop()
		engine.disconnectNodeOutput(playerNode)
		engine.detach(playerNode)
		isAttached = false
		isConnected = false
	}
}


