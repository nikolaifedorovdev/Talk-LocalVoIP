//
//  CallConnectScreenFactory.swift
//  Talk
//
//  Created by Федоров Николай on 24.06.2026.
//

import SwiftUI

enum CallConnectScreenFactory {
	static func makeCallConnectScreen() -> some View {
		let deviceDirectory = RemoteDeviceDirectory()
		let currentDevice = CurrentDeviceStorage().currentDevice()
		let networkTransport = CallNetworkTransport(currentDevice: currentDevice, deviceDirectory: deviceDirectory)
		
		let callSessionManager = CallSessionManager(
			currentDevice: currentDevice,
			networkTransport: networkTransport,
			audioSession: AudioSessionService(),
			microphone: MicrophoneAudioService(),
			speaker: SpeakerAudioService(),
			codec: makeCodec(),
			jitterBuffer: AudioJitterBuffer()
		)
		
		let viewModel = CallConnectViewModel(callSessionManager: callSessionManager)
		
		return CallConnectScreen(viewModel: viewModel)
	}
	
	static private func makeCodec() -> VoiceCodecProtocol {
		do {
			return try OpusVoiceCodec()
		} catch {
			Log.audio.error("Failed to create Opus codec")
			preconditionFailure("Codec init failed")
		}
	}
}
