//
//  CallConnectViewModel.swift
//  Talk
//
//  Created by Федоров Николай on 23.06.2026.
//

import Foundation
import Combine

@Observable
@MainActor
final class CallConnectViewModel: ObservableObject {
	
	// MARK: - Properties
	
	private(set) var devices: [RemoteDevice] = []
	private(set) var callState: CallState = .ready
	private(set) var isDiscoveryActive = false
	
	var formattedCallDuration: String {
		Duration.seconds(callDurationSeconds)
			.formatted(.time(pattern: .minuteSecond))
	}
	
	// MARK: - Private properties
	
	private let callSessionManager: CallSessionManagerProtocol
	private var callDurationSeconds = 0
	private var callTimerTask: Task<Void, Never>?

	// MARK: - Construction
	
	init(callSessionManager: CallSessionManagerProtocol) {
		self.callSessionManager = callSessionManager
		connectServices()
	}
 
	func startAdvertising() {
		callSessionManager.startAdvertising()
	}
	
	func stopAdvertising() {
		callSessionManager.stopAdvertising()
	}
	
	func toggleDiscovery() {
		if isDiscoveryActive {
			isDiscoveryActive = false
			callSessionManager.stopDeviceResearch()
		} else {
			isDiscoveryActive = true
			callSessionManager.startDeviceResearch()
		}
	}
	
	func call(_ device: RemoteDevice) {
		callSessionManager.call(device)
	}
	
	func acceptCall() {
		callSessionManager.acceptCall()
	}
	
	func rejectCall() {
		callSessionManager.rejectCall()
	}
	
	func endCall() {
		callSessionManager.endCall()
	}
	
	// MARK: - Private functions

	private func connectServices() {
		callSessionManager.onDevicesChanged = { [weak self] devices in
			Task { @MainActor in
				self?.devices = devices
			}
		}
		
		callSessionManager.onCallStateChanged = { [weak self] state in
			Task { @MainActor in
				guard let self else { return }
				
				self.callState = state
				
				switch state {
				case .active:
					self.startCallTimer()
				default:
					self.stopCallTimer()
				}
			}
		}
	}
	
	private func startCallTimer() {
		stopCallTimer()
		callDurationSeconds = 0
		
		callTimerTask = Task { @MainActor in
			while !Task.isCancelled {
				try? await Task.sleep(for: .seconds(1))
				
				guard !Task.isCancelled else { return }
				
				callDurationSeconds += 1
			}
		}
	}
	
	private func stopCallTimer() {
		callTimerTask?.cancel()
		callTimerTask = nil
		
		callDurationSeconds = 0
	}
}
