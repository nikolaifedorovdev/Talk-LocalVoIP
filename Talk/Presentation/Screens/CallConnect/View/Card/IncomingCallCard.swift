//
//  IncomingCallCard.swift
//  Talk
//
//  Created by Федоров Николай on 23.06.2026.
//

import SwiftUI

struct IncomingCallCard: View {
	
	// MARK: - Private properties
	
	private let title: String
	private let onAccept: () -> Void
	private let onReject: () -> Void
	
	// MARK: - Construction

	init(title: String,
		 onAccept: @escaping () -> Void,
		 onReject: @escaping () -> Void) {
		self.title = title
		self.onAccept = onAccept
		self.onReject = onReject
	}
	
	// MARK: - Body

	var body: some View {
		VStack(spacing: 16) {
			Text("Входящий вызов")
				.font(.headline)
				.foregroundStyle(.white)
			
			Text(title)
				.foregroundStyle(.gray)
			
			HStack {
				Button("Отклонить", action: onReject)
					.foregroundStyle(.white)
					.frame(maxWidth: .infinity)
					.padding()
					.background(.red.opacity(0.75), in: RoundedRectangle(cornerRadius: 16))
				
				Button("Принять", action: onAccept)
					.foregroundStyle(.black)
					.frame(maxWidth: .infinity)
					.padding()
					.background(.white, in: RoundedRectangle(cornerRadius: 16))
			}
		}
		.padding()
		.background(.white.opacity(0.08))
		.clipShape(RoundedRectangle(cornerRadius: 22))
	}
}
