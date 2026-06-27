//
//  CallStatusCard.swift
//  Talk
//
//  Created by Федоров Николай on 23.06.2026.
//

import SwiftUI

struct CallStatusCard: View {
	
	// MARK: - Private properties
	
	private let title: String
	private let subtitle: String
	private let duration: String?
	private let onEnd: () -> Void
	
	// MARK: - Construction
	
	init(title: String,
		 subtitle: String,
		 duration: String? = nil,
		 onEnd: @escaping () -> Void) {
		self.title = title
		self.subtitle = subtitle
		self.duration = duration
		self.onEnd = onEnd
	}

	// MARK: - Body

	var body: some View {
		VStack(spacing: 12) {
			Text(title)
				.font(.headline)
				.foregroundStyle(.white)
			
			Text(subtitle)
				.foregroundStyle(.gray)
			
			if let duration {
				Text(duration)
					.font(.system(size: 20, weight: .bold, design: .monospaced))
					.foregroundStyle(.white)
			}
			
			Button("Завершить", action: onEnd)
				.foregroundStyle(.white)
				.padding()
				.background(.red.opacity(0.75), in: RoundedRectangle(cornerRadius: 16))
		}
		.padding()
		.background(.white.opacity(0.08))
		.clipShape(RoundedRectangle(cornerRadius: 22))
	}
}
