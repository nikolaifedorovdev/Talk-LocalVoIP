//
//  SignalMessage.swift
//  Talk
//
//  Created by Федоров Николай on 22.06.2026.
//

import Foundation

enum SignalMessageType: String, Codable {
	case invite
	case accept
	case reject
	case end
}

struct SignalMessage: Codable {
	let type: SignalMessageType
	let callId: UUID
	let senderId: String
	let senderName: String
	let senderPort: UInt16
	
	init(type: SignalMessageType,
		 callId: UUID,
		 senderId: String,
		 senderName: String,
		 senderPort: UInt16 = NetworkConfiguration.port) {
		self.type = type
		self.callId = callId
		self.senderId = senderId
		self.senderName = senderName
		self.senderPort = senderPort
	}
}
