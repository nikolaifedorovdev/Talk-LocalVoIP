//
//  CallConnectScreen.swift
//  Talk
//
//  Created by Федоров Николай on 23.06.2026.
//

import SwiftUI

struct CallConnectScreen: View {
	
	// MARK: - Private properties
	
	@State private var viewModel: CallConnectViewModel
	@State private var selectedDevice: RemoteDevice?
		
	// MARK: - Construction
	
	init(viewModel: CallConnectViewModel) {
		_viewModel = State(initialValue: viewModel)
	}
	
	// MARK: - Body
	
	var body: some View {
		content
			.onAppear {
				viewModel.startAdvertising()
			}
			.onDisappear {
				viewModel.stopAdvertising()
			}
	}
	
	private var content: some View {
		ZStack {
			Color.black.ignoresSafeArea()
			
			VStack(spacing: 24) {
				header
				discoveryButton
				devicesList
				callStatus
			}
			.padding(20)
		}
		.sheet(item: $selectedDevice) { device in
			CallBottomSheet(title: device.name) {
				selectedDevice = nil
				viewModel.call(device)
			}
			.presentationDetents([.medium])
			.presentationDragIndicator(.visible)
		}
	}
	
	private var header: some View {
		VStack(spacing: 8) {
			Text("Talk")
				.font(.system(size: 36, weight: .bold))
				.foregroundStyle(.white)
			
			Text("Локальные VoIP-звонки. Толк с Talk 🗯️")
				.font(.system(size: 15))
				.foregroundStyle(.gray)
		}
	}
	
	private var discoveryButton: some View {
		Button {
			viewModel.toggleDiscovery()
		} label: {
			Text(viewModel.isDiscoveryActive ? "Остановить поиск" : "Начать поиск")
				.foregroundStyle(.black)
				.frame(maxWidth: .infinity)
				.padding()
				.background(.white)
				.clipShape(RoundedRectangle(cornerRadius: 18))
		}
	}
	
	private var devicesList: some View {
		VStack(alignment: .leading, spacing: 12) {
			Text("Устройства")
				.font(.headline)
				.foregroundStyle(.white)
			
			if viewModel.devices.isEmpty {
				Text("Нужно начать поиск и открыть приложение на другом устройстве")
					.foregroundStyle(.gray)
					.frame(maxWidth: .infinity)
					.padding()
					.background(.white.opacity(0.08))
					.clipShape(RoundedRectangle(cornerRadius: 20))
			} else {
				ForEach(viewModel.devices) { device in
					DeviceRow(device: device) {
						selectedDevice = device
					}
				}
			}
		}
	}
	
	@ViewBuilder
	private var callStatus: some View {
		switch viewModel.callState {
		case .ready:
			Text("Готов к звонку")
				.foregroundStyle(.gray)
		case .calling(let remoteDevice):
			CallStatusCard(title: "Звоним",subtitle: remoteDevice.name) {
				viewModel.endCall()
			}
		case .incoming(let remoteDevice):
			IncomingCallCard(
				title: remoteDevice.name,
				onAccept: viewModel.acceptCall,
				onReject: viewModel.rejectCall
			)
		case .active(let remoteDevice):
			CallStatusCard(
				title: "Разговор идет",
				subtitle: remoteDevice.name,
				duration: viewModel.formattedCallDuration
			) {
				viewModel.endCall()
			}
		case .ended:
			Text("Звонок завершен")
				.foregroundStyle(.gray)
		}
	}
}

