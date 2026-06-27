//
//  AudioSessionService.swift
//  Talk
//
//  Created by Федоров Николай on 22.06.2026.
//

import AVFoundation

protocol AudioSessionServiceProtocol {
	func activate() -> Bool
	func deactivate()
}

final class AudioSessionService: AudioSessionServiceProtocol {
	
	// MARK: - Functions
	
	func activate() -> Bool {
		let session = AVAudioSession.sharedInstance()
		
		do {
			try session.setCategory(
				.playAndRecord,
				mode: .videoChat,
				options: [.defaultToSpeaker, .allowBluetoothHFP]
			)
			
			try session.setPreferredSampleRate(AudioConfiguration.sampleRate)
			try session.setPreferredIOBufferDuration(AudioConfiguration.ioBufferDuration)
			try session.setActive(true)
			return true
		} catch {
			Log.audio.error("Audio session activate errors: \(error)")
			return false
		}
	}
	
	func deactivate() {
		do {
			try AVAudioSession.sharedInstance().setActive(false)
		} catch {
			Log.audio.error("Audio session deactivate error: \(error)")
		}
	}
}
