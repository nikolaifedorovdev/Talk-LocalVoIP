//
//  RemoteDeviceDirectory.swift
//  Talk
//
//  Created by Федоров Николай on 22.06.2026.
//

import Network

protocol RemoteDeviceDirectoryProtocol {
	func register(_ endpoint: NWEndpoint, for remoteDevice: RemoteDevice)
	func endpoint(for remoteDevice: RemoteDevice) -> NWEndpoint?
}

final class RemoteDeviceDirectory: RemoteDeviceDirectoryProtocol {
	
	// MARK: - Private properties
	
	private var endpoints: [String: NWEndpoint] = [:]
	
	// MARK: - Functions
	
	func register(_ endpoint: NWEndpoint, for remoteDevice: RemoteDevice) {
		endpoints[remoteDevice.id] = endpoint
	}
	
	func endpoint(for remoteDevice: RemoteDevice) -> NWEndpoint? {
		endpoints[remoteDevice.id]
	}
}
