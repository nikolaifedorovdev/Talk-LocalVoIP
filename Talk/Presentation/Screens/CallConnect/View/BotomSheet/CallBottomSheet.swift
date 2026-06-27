//
//  CallBottomSheet.swift
//  Talk
//
//  Created by Федоров Николай on 23.06.2026.
//

import SwiftUI

struct CallBottomSheet: View {
	
	// MARK: - Private properties
	
	private let title: String
	private let onCall: () -> Void
	
	// MARK: - Construction

	init(title: String,
		 onCall: @escaping () -> Void) {
		self.title = title
		self.onCall = onCall
	}
	
	// MARK: - Body

	var body: some View {
		ZStack {
			Color.black.ignoresSafeArea()
			
			VStack(spacing: 20) {
				Image(systemName: "iphone")
					.font(.system(size: 34))
					.foregroundStyle(.black)
					.frame(width: 76, height: 76)
					.background(.white)
					.clipShape(Circle())
				
				Text(title)
					.font(.title2.bold())
					.foregroundStyle(.white)
				
				Button("Позвонить", action: onCall)
					.foregroundStyle(.black)
					.frame(maxWidth: .infinity)
					.padding()
					.background(.white)
					.clipShape(RoundedRectangle(cornerRadius: 18))
			}
			.padding(24)
		}
	}
}
