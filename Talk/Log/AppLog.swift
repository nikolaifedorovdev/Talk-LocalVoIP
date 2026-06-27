//
//  AppLog.swift
//  Talk
//
//  Created by Федоров Николай on 23.06.2026.
//

import OSLog

protocol AppLogProtocol {
	func error(_ message: String)
}

final class AppLog: AppLogProtocol {
	
	// MARK: - Private properties
	
	private let logger: Logger
	private let category: String
	
	// MARK: - Construction
	
	init(category: String) {
		self.logger = Logger(subsystem: "Talk", category: category)
		self.category = category.uppercased()
	}
	
	// MARK: - Functions
	
	func error(_ message: String) {
		logger.error("\(message, privacy: .public)")
	}
}
