//
//  DeviceRow.swift
//  Talk
//
//  Created by Федоров Николай on 23.06.2026.
//

import SwiftUI

struct DeviceRow: View {
	
	// MARK: - Private properties
	
	private let device: RemoteDevice
	private let onTap: () -> Void
	
	// MARK: - Construction

	init(device: RemoteDevice,
		 onTap: @escaping () -> Void) {
		self.device = device
		self.onTap = onTap
	}
	
	// MARK: - Body

	var body: some View {
		Button(action: onTap) {
			HStack {
				Image(systemName: "iphone")
					.foregroundStyle(.black)
					.frame(width: 44, height: 44)
					.background(.white)
					.clipShape(Circle())
				
				VStack(alignment: .leading) {
					Text(device.name)
						.font(.headline)
						.foregroundStyle(.white)
					
					Text("Доступен по \(device.serviceType)")
						.font(.caption)
						.foregroundStyle(.gray)
				}
				
				Spacer()
				
				Image(systemName: "phone.fill")
					.foregroundStyle(.white)
			}
			.padding()
			.background(.white.opacity(0.08))
			.clipShape(RoundedRectangle(cornerRadius: 20))
		}
	}
}
