//
//  Log.swift
//  Talk
//
//  Created by Федоров Николай on 23.06.2026.
//

enum Log {
	static let network: AppLogProtocol = AppLog(category: "Network")
	static let audio: AppLogProtocol = AppLog(category: "Audio")
	static let call: AppLogProtocol = AppLog(category: "Call")
}
