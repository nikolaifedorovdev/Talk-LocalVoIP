//
//  AudioConfiguration.swift
//  Talk
//
//  Created by Федоров Николай on 25.06.2026.
//

import Foundation
import AVFAudio

enum AudioConfiguration {
	static let sampleRate: Double = 48_000
	static let channelCount: AVAudioChannelCount = 1
	static let ioBufferDuration: TimeInterval = 0.02
	static let microphoneBus: AVAudioNodeBus = 0
	static let microphoneBufferSize: AVAudioFrameCount = 960
	static let maxEncodedPacketSize = 4_000
}
