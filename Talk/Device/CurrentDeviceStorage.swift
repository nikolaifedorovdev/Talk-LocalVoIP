//
//  CurrentDeviceStorage.swift
//  Talk
//
//  Created by Федоров Николай on 23.06.2026.
//

import Foundation

struct CurrentDevice {
	let id: String
	let name: String
}

protocol CurrentDeviceStorageProtocol {
	func currentDevice() -> CurrentDevice
}

final class CurrentDeviceStorage: CurrentDeviceStorageProtocol {
	
	// MARK: - Constants
	
	private enum Constants {
		static let idKey = "talk.currentDeviceId"
		static let nameKey = "talk.currentDeviceName"
	}
	
	// MARK: - Functions
	
	func currentDevice() -> CurrentDevice {
		let id = existingValue(forKey: Constants.idKey) ?? createAndSaveValue(UUID().uuidString, forKey: Constants.idKey)
		let name = existingValue(forKey: Constants.nameKey) ?? createAndSaveValue("Device \(id.prefix(6))", forKey: Constants.nameKey)
		
		return CurrentDevice(id: id, name: name)
	}

	// MARK: - Private functions
	
	private func existingValue(forKey key: String) -> String? {
		UserDefaults.standard.string(forKey: key)
	}
	
	private func createAndSaveValue(_ value: String, forKey key: String) -> String {
		UserDefaults.standard.set(value, forKey: key)
		return value
	}
}
