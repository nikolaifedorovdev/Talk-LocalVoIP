//
//  UDPTransport.swift
//  Talk
//
//  Created by Федоров Николай on 22.06.2026.
//

import Network
import Foundation

protocol CallNetworkTransportProtocol: AnyObject {
	var onDevicesChanged: (([RemoteDevice]) -> Void)? { get set }
	var onSignalReceived: ((SignalMessage, RemoteDevice) -> Void)? { get set }
	var onAudioReceived: ((AudioPacket) -> Void)? { get set }
	
	func startListener()
	func stopListener()
	
	func startBrowser()
	func stopBrowser()
	
	func sendSignal(_ message: SignalMessage, to remoteDevice: RemoteDevice)
	func sendAudio(_ packet: AudioPacket, to remoteDevice: RemoteDevice)
}

final class CallNetworkTransport: CallNetworkTransportProtocol {
	
	// MARK: Properties

	var onSignalReceived: ((SignalMessage, RemoteDevice) -> Void)?
	var onAudioReceived: ((AudioPacket) -> Void)?
	var onDevicesChanged: (([RemoteDevice]) -> Void)?

	// MARK: Pivate properties

	private let currentDevice: CurrentDevice
	private let deviceDirectory: RemoteDeviceDirectory
	private var queue = DispatchQueue(label: "talk.call.network")
	
	private var listener: NWListener?
	private var browser: NWBrowser?
	
	// MARK: Construction
	
	init(currentDevice: CurrentDevice,
		 deviceDirectory: RemoteDeviceDirectory) {
		self.currentDevice = currentDevice
		self.deviceDirectory = deviceDirectory
	}
	
	// MARK: Functions
	
	func startListener() {
		do {
			guard let port = NWEndpoint.Port(rawValue: NetworkConfiguration.port) else { return }
			
			let listener = try NWListener(using: .udp, on: port)
			listener.service = NWListener.Service(name: currentDevice.id, type: NetworkConfiguration.serviceType)
			
			listener.newConnectionHandler = { [weak self] connection in
				self?.handle(connection)
			}
			
			self.listener = listener
			listener.start(queue: queue)
		} catch {
			Log.network.error("UDP listener error: \(error)")
		}
	}
	
	func startBrowser() {
		let descriptor = NWBrowser.Descriptor.bonjour(type: NetworkConfiguration.serviceType, domain: nil)
		let browser = NWBrowser(for: descriptor, using: .udp)
		
		browser.browseResultsChangedHandler = { [weak self] results, _ in
			self?.handle(results)
		}
		
		self.browser = browser
		browser.start(queue: queue)
	}
	
	func stopListener() {
		listener?.cancel()
		listener = nil
	}
	
	func stopBrowser() {
		browser?.cancel()
		browser = nil
	}
	
	func sendSignal(_ message: SignalMessage, to remoteDevice: RemoteDevice) {
		send(.signal(message), to: remoteDevice)
	}
	
	func sendAudio(_ packet: AudioPacket, to remoteDevice: RemoteDevice) {
		send(.audio(packet), to: remoteDevice)
	}
	
	// MARK: - Private functions

	private func send(_ message: NetworkMessage, to device: RemoteDevice) {
		guard let endpoint = deviceDirectory.endpoint(for: device),
				let data = try? JSONEncoder().encode(message) else { return }
		
		let connection = NWConnection(to: endpoint, using: .udp)
		connection.start(queue: queue)
		
		connection.send(content: data, completion: .contentProcessed { error in
			if let error {
				Log.network.error("UDP send error: \(error)")
			}
			connection.cancel()
		})
	}
	
	private func receive(on connection: NWConnection) {
		connection.receiveMessage { [weak self] data, _, _, error in
			guard let self else { return }
			
			if let error {
				Log.network.error("UDP receive error: \(error)")
			}
			
			if let data {
				decodeAndHandle(data, endpoint: connection.endpoint)
			}
			
			self.receive(on: connection)
		}
	}
	
	private func handle(_ results: Set<NWBrowser.Result>) {
		let devices = results.compactMap { result -> RemoteDevice? in
			guard case let .service(name, type, _, _ ) = result.endpoint else {
				return nil
			}
			guard name != currentDevice.id else { return nil }
			
			let device = RemoteDevice(
				id: name,
				name: "Device \(name.prefix(6))",
				serviceType: type
			)
			deviceDirectory.register(result.endpoint, for: device)
			
			return device
		}
		onDevicesChanged?(devices)
	}
	
	private func handle(_ connection: NWConnection) {
		connection.start(queue: queue)
		receive(on: connection)
	}
	
	private func handle(_ message: NetworkMessage, endpoint: NWEndpoint) {
		switch message {
		case .signal(let signal):
			let device = RemoteDevice(
				id: signal.senderId,
				name: signal.senderName,
				serviceType: NetworkConfiguration.serviceType
			)
			
			if case let .hostPort(host, _) = endpoint,
				let port = NWEndpoint.Port(rawValue: signal.senderPort) {
				let stableEndpoint = NWEndpoint.hostPort(host: host, port: port)
				deviceDirectory.register(stableEndpoint, for: device)
			}
			
			onSignalReceived?(signal, device)
		case .audio(let packet):
			onAudioReceived?(packet)
		}
	}
	
	private func decodeAndHandle(_ data: Data, endpoint: NWEndpoint) {
		do {
			let message = try JSONDecoder().decode(NetworkMessage.self, from: data)
			handle(message, endpoint: endpoint)
		} catch {
			Log.network.error("Network message decode failed: \(error.localizedDescription)")
		}
	}
}
