//
//  CallState.swift
//  Talk
//
//  Created by Федоров Николай on 22.06.2026.
//

import Foundation

enum CallState {
	case ready
	case calling(RemoteDevice)
	case incoming(RemoteDevice)
	case active(RemoteDevice)
	case ended
}
