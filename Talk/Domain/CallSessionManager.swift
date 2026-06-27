//
//  CallSessionManager.swift
//  Talk
//
//  Created by Федоров Николай on 23.06.2026.
//

import AVFoundation

protocol CallSessionManagerProtocol: AnyObject {
	var onDevicesChanged: (([RemoteDevice]) -> Void)? { get set }
	var onCallStateChanged: ((CallState) -> Void)? { get set }
	var isDiscoveryActive: Bool { get }
	
	func startAdvertising()
	func stopAdvertising()
	
	func startDeviceResearch()
	func stopDeviceResearch()
	
	func call(_ device: RemoteDevice)
	func acceptCall()
	func rejectCall()
	func endCall()
}

final class CallSessionManager: CallSessionManagerProtocol {

	// MARK: - Properties
	
	var onDevicesChanged: (([RemoteDevice]) -> Void)?
	var onCallStateChanged: ((CallState) -> Void)?
	
	private(set) var isDiscoveryActive: Bool = false

	// MARK: - Private properties

	private let currentDevice: CurrentDevice
	private let networkTransport: CallNetworkTransportProtocol
	private let audioSession: AudioSessionServiceProtocol
	private let microphone: MicrophoneAudioServiceProtocol
	private let speaker: SpeakerAudioServiceProtocol
	private let codec: VoiceCodecProtocol
	private let jitterBuffer: AudioJitterBufferProtocol
	
	private var activeDevice: RemoteDevice?
	private var activeCallId: UUID?
	private var sequenceNumber: UInt32 = 0
	
	// MARK: - Construction
	
	init(currentDevice: CurrentDevice,
		 networkTransport: CallNetworkTransportProtocol,
		 audioSession: AudioSessionServiceProtocol,
		 microphone: MicrophoneAudioServiceProtocol,
		 speaker: SpeakerAudioServiceProtocol,
		 codec: VoiceCodecProtocol,
		 jitterBuffer: AudioJitterBufferProtocol) {
		self.currentDevice = currentDevice
		self.networkTransport = networkTransport
		self.audioSession = audioSession
		self.microphone = microphone
		self.speaker = speaker
		self.codec = codec
		self.jitterBuffer = jitterBuffer
		
		connectServices()
	}

	// MARK: - Functions
	
	func startAdvertising() {
		networkTransport.startListener()
	}
	
	func stopAdvertising() {
		networkTransport.stopListener()
	}
	
	func startDeviceResearch() {
		guard !isDiscoveryActive else { return }
		
		networkTransport.startBrowser()
		isDiscoveryActive = true
	}
	
	func stopDeviceResearch() {
		networkTransport.stopBrowser()
		isDiscoveryActive = false
		onDevicesChanged?([])
	}
	
	func call(_ device: RemoteDevice) {
		let callId = UUID()
		
		activeDevice = device
		activeCallId = callId
		
		onCallStateChanged?(.calling(device))
		
		let signal = SignalMessage(
			type: .invite,
			callId: callId,
			senderId: currentDevice.id,
			senderName: currentDevice.name
		)
		
		networkTransport.sendSignal(signal, to: device)
	}
	
	func acceptCall() {
		guard let activeDevice,
			  let activeCallId else { return }
		
		let signal = SignalMessage(
			type: .accept,
			callId: activeCallId,
			senderId: currentDevice.id,
			senderName: currentDevice.name
		)
		
		networkTransport.sendSignal(signal, to: activeDevice)
		
		startAudio()
		onCallStateChanged?(.active(activeDevice))
	}
	
	func rejectCall() {
		guard let activeDevice,
			  let activeCallId else { return }
		
		let signal = SignalMessage(
			type: .reject,
			callId: activeCallId,
			senderId: currentDevice.id,
			senderName: currentDevice.name
		)
		
		networkTransport.sendSignal(signal, to: activeDevice)
		finishCall()
	}
	
	func endCall() {
		if let activeDevice,
		   let activeCallId {
			let signal = SignalMessage(
				type: .end,
				callId: activeCallId,
				senderId: currentDevice.id,
				senderName: currentDevice.name
			)
			
			networkTransport.sendSignal(signal, to: activeDevice)
		}
		
		finishCall()
	}
	
	// MARK: - Private functions

	private func connectServices() {
		networkTransport.onDevicesChanged = { [weak self] devices in
			self?.onDevicesChanged?(devices)
		}
		
		networkTransport.onSignalReceived = { [weak self] signal, device in
			self?.handle(signal, from: device)
		}
		
		networkTransport.onAudioReceived = { [weak self] packet in
			self?.handle(packet)
		}
		
		microphone.onAudioBuffer = { [weak self] buffer in
			self?.sendAudio(buffer)
		}
	}
	
	private func handle(_ signal: SignalMessage, from device: RemoteDevice) {
		switch signal.type {
		case .invite:
			activeDevice = device
			activeCallId = signal.callId
			
			onCallStateChanged?(.incoming(device))
		case .accept:
			activeDevice = device
			activeCallId = signal.callId
		
			startAudio()
			
			onCallStateChanged?(.active(device))
		case .reject, .end:
			finishCall()
		}
	}
	
	private func handle(_ packet: AudioPacket) {
		jitterBuffer.insert(packet)
		guard let packetToPlay = jitterBuffer.nextPacket() else { return }
		
		do {
			let buffer = try codec.decode(packetToPlay.payload)
			speaker.play(buffer)
		} catch {
			Log.audio.error("Decode failed: \(error.localizedDescription)")
		}
	}
	
	private func startAudio() {
		guard audioSession.activate() else {
			Log.audio.error("Audio was not started because session activation failed")
			return
		}
	
		jitterBuffer.reset()
		sequenceNumber = 0
		
		speaker.attach()
		microphone.start()
	}
	
	private func sendAudio(_ buffer: AVAudioPCMBuffer) {
		guard let activeDevice else { return }
		
		do {
			let encodedData = try codec.encode(buffer)
			let audioPacket = AudioPacket(sequenceNumber: sequenceNumber, payload: encodedData)
			networkTransport.sendAudio(audioPacket, to: activeDevice)
			sequenceNumber += 1
		} catch {
			Log.audio.error("Encode failed: \(error.localizedDescription)")
		}
	}
	
	private func finishCall() {
		let isActiveCall = activeCallId != nil
		
		microphone.stop()
		speaker.stop()
		audioSession.deactivate()

		activeDevice = nil
		activeCallId = nil
		
		onCallStateChanged?(isActiveCall ? .ended : .ready)
	}
}
