//
//  AudioJitterBuffer.swift
//  Talk
//
//  Created by Федоров Николай on 23.06.2026.
//

protocol AudioJitterBufferProtocol {
	func insert(_ packet: AudioPacket)
	func nextPacket() -> AudioPacket?
	func reset()
}

final class AudioJitterBuffer: AudioJitterBufferProtocol {
	
	// MARK: - Private properties
	
	private var packets: [UInt32: AudioPacket] = [:]
	private var expectedSequenceNumber: UInt32?
	private let minimumBufferedPackets = 3
	
	// MARK: - Functions
	
	func insert(_ packet: AudioPacket) {
		packets[packet.sequenceNumber] = packet
		
		if expectedSequenceNumber == nil {
			expectedSequenceNumber = packet.sequenceNumber
		}
	}
	
	func nextPacket() -> AudioPacket? {
		guard let sequenceNumber = expectedSequenceNumber,
			  packets.count >=  minimumBufferedPackets else { return nil }
		
		let packet = packets.removeValue(forKey: sequenceNumber)
		expectedSequenceNumber = sequenceNumber + 1
		
		return packet
	}
	
	func reset() {
		packets.removeAll()
		expectedSequenceNumber = nil
	}
}
