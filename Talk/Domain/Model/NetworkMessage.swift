//
//  NetworkMessage.swift
//  Talk
//
//  Created by Федоров Николай on 22.06.2026.
//

enum NetworkMessage: Codable {
	case signal(SignalMessage)
	case audio(AudioPacket)
}
