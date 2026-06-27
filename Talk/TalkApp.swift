//
//  TalkApp.swift
//  Talk
//
//  Created by Федоров Николай on 22.06.2026.
//

import SwiftUI

@main
struct TalkApp: App {
	var body: some Scene {
		WindowGroup {
			CallConnectScreenFactory.makeCallConnectScreen()
		}
	}
}
