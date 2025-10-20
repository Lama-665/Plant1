//
//  ContentView.swift
//  Plant
//
//  Created by Lama Alsuhabani on 27/04/1447 AH.
//

import SwiftUI

struct ContentView: View {
    @State private var isSheetPresented: Bool = false

    // Simple reminder form state
    @State private var plantName: String = "Pothos"
    @State private var selectedRoom: String = "Bedroom"
    @State private var selectedLight: String = "Full sun"
    @State private var wateringDays: String = "Every day"
    @State private var waterAmount: String = "20–50 ml"

    var body: some View {
        ZStack {
            // Background
            Color.black
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer(minLength: 80)

                Image(systemName: "leaf.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 160, height: 160)
                    .foregroundStyle(.mint)
                    .symbolRenderingMode(.hierarchical)

                Text("Start your plant journey!")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)

                Text("Now all your plants will be in one place and we will help you take care of them :) 🌿")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.7))
                    .padding(.horizontal, 28)

                Spacer()

                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
                        isSheetPresented = true
                    }
                } label: {
                    Text("Set Plant Reminder")
                        .font(.headline)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                }
                .background(Color.mint)
                .clipShape(Capsule())
                .padding(.horizontal, 40)

                Spacer(minLength: 40)
            }

            if isSheetPresented {
                GlassSheet(title: "Set Reminder", onClose: dismissSheet, onConfirm: saveReminder) {
                    ReminderForm(
                        plantName: $plantName,
                        selectedRoom: $selectedRoom,
                        selectedLight: $selectedLight,
                        wateringDays: $wateringDays,
                        waterAmount: $waterAmount
                    )
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(1)
            }
        }
    }

    private func dismissSheet() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
            isSheetPresented = false
        }
    }

    private func saveReminder() {
        // You can connect this with your data layer or notifications later.
        dismissSheet()
    }
}

// MARK: - Glass Sheet Container

private struct GlassSheet<Content: View>: View {
    let title: String
    let onClose: () -> Void
    let onConfirm: () -> Void
    @ViewBuilder var content: () -> Content

    @State private var dragOffsetY: CGFloat = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            // Dimmed background
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture { onClose() }

            VStack(spacing: 16) {
                // Header
                HStack {
                    Button(action: onClose) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    Spacer()
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.white)
                    Spacer()
                    Button(action: onConfirm) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(.mint)
                    }
                }

                // Content
                content()
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .frame(height: 560)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: .black.opacity(0.25), radius: 20, y: -4)
            .padding(.horizontal, 12)
            .offset(y: dragOffsetY)
            .gesture(
                DragGesture(minimumDistance: 8)
                    .onChanged { value in
                        dragOffsetY = max(value.translation.height, 0)
                    }
                    .onEnded { value in
                        if value.translation.height > 120 {
                            onClose()
                        }
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
                            dragOffsetY = 0
                        }
                    }
            )
            .safeAreaPadding(.bottom, 12)
        }
        .ignoresSafeArea()
    }
}

// MARK: - Reminder Form

private struct ReminderForm: View {
    @Binding var plantName: String
    @Binding var selectedRoom: String
    @Binding var selectedLight: String
    @Binding var wateringDays: String
    @Binding var waterAmount: String

    private let roomOptions = ["Bedroom", "Living room", "Kitchen", "Office"]
    private let lightOptions = ["Full sun", "Partial", "Shade"]
    private let frequencyOptions = ["Every day", "Every 2 days", "Weekly"]
    private let waterOptions = ["10–20 ml", "20–50 ml", "50–100 ml"]

    var body: some View {
        VStack(spacing: 16) {
            RoundedField {
                TextField("Plant Name", text: $plantName)
                    .textInputAutocapitalization(.words)
                    .foregroundStyle(.white)
            }

            GroupBoxBackground {
                MenuRow(icon: "bed.double.fill", title: "Room", selection: $selectedRoom, options: roomOptions)
                Divider().overlay(Color.white.opacity(0.12))
                MenuRow(icon: "sun.max.fill", title: "Light", selection: $selectedLight, options: lightOptions)
            }

            GroupBoxBackground {
                MenuRow(icon: "drop.fill", title: "Watering Days", selection: $wateringDays, options: frequencyOptions)
                Divider().overlay(Color.white.opacity(0.12))
                MenuRow(icon: "drop", title: "Water", selection: $waterAmount, options: waterOptions)
            }

            Spacer()
        }
    }
}

// MARK: - Small building blocks

private struct RoundedField<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.12))
            )
    }
}

private struct GroupBoxBackground<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(spacing: 0) { content() }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.10))
            )
    }
}

private struct MenuRow: View {
    let icon: String
    let title: String
    @Binding var selection: String
    let options: [String]

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.white.opacity(0.9))
            Text(title)
                .foregroundStyle(.white)
            Spacer()
            Menu {
                ForEach(options, id: \.self) { option in
                    Button(option) { selection = option }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(selection)
                        .foregroundStyle(.white.opacity(0.8))
                    Image(systemName: "chevron.down")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.6))
                }
                .padding(.vertical, 6)
                .padding(.horizontal, 10)
                .background(Color.white.opacity(0.06))
                .clipShape(Capsule())
            }
        }
        .font(.subheadline)
    }
}

#Preview {
    ContentView()
}
