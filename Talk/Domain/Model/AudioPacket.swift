//
//  AudioPacket.swift
//  Talk
//
//  Created by Федоров Николай on 22.06.2026.
//

import Foundation

struct AudioPacket: Codable {
	let sequenceNumber: UInt32
	let payload: Data
}
