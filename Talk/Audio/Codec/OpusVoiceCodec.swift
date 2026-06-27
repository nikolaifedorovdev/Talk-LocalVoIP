//
//  OpusVoiceCodec.swift
//  Talk
//
//  Created by Федоров Николай on 23.06.2026.
//

import AVFoundation
import Opus

enum OpusVoiceCodecError: Error {
	case invalidFormat
}

protocol VoiceCodecProtocol {
	func encode(_ buffer: AVAudioPCMBuffer) throws -> Data
	func decode(_ data: Data) throws -> AVAudioPCMBuffer
}

final class OpusVoiceCodec: VoiceCodecProtocol {
	
	// MARK: - Private properties
	
	private let encoder: Opus.Encoder
	private let decoder: Opus.Decoder
		
	// MARK: - Construction
	
	init() throws {
		guard let format = AVAudioFormat(
			commonFormat: .pcmFormatFloat32,
			sampleRate: AudioConfiguration.sampleRate,
			channels: 1,
			interleaved: false
		) else { throw OpusVoiceCodecError.invalidFormat }
		
		encoder = try Opus.Encoder(format: format, application: .voip)
		decoder = try Opus.Decoder(format: format)
	}
	
	// MARK: - Functions
	
	func encode(_ buffer: AVAudioPCMBuffer) throws -> Data {
		var encodedData = Data(count: AudioConfiguration.maxEncodedPacketSize)
		let encodedByteCount = try encoder.encode(buffer, to: &encodedData)
		encodedData.count = encodedByteCount
		
		return encodedData
	}
	
	func decode(_ data: Data) throws -> AVAudioPCMBuffer {
		try decoder.decode(data)
	}
}
