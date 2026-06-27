//
//  MicrophoneAudioService.swift
//  Talk
//
//  Created by Федоров Николай on 23.06.2026.
//

import AVFoundation

protocol MicrophoneAudioServiceProtocol: AnyObject {
	var onAudioBuffer: ((AVAudioPCMBuffer) -> Void)? { get set }
	
	func start()
	func stop()
}

class MicrophoneAudioService: MicrophoneAudioServiceProtocol {
	
	// MARK: - Properties
	
	var onAudioBuffer: ((AVAudioPCMBuffer) -> Void)?
	
	// MARK: - Private properties
	
	private let engine = AVAudioEngine()
	
	// MARK: - Functions
	
	func start() {
		let inputNode = engine.inputNode
		let inputFormat = inputNode.outputFormat(forBus: AudioConfiguration.microphoneBus)
				
		inputNode.installTap(
			onBus: AudioConfiguration.microphoneBus,
			bufferSize: AudioConfiguration.microphoneBufferSize,
			format: inputFormat
		) { [weak self] buffer, _ in
			self?.onAudioBuffer?(buffer)
		}
		
		do {
			try engine.start()
		} catch {
			Log.audio.error("Microphone start failed: \(error)")
		}
	}
	
	func stop() {
		engine.inputNode.removeTap(onBus: AudioConfiguration.microphoneBus)
		engine.stop()
	}
}
