//
//  SOSView.swift
//  PatientAI
//
//  Created by Nandinee on 08/04/26.
//

import SwiftUI

struct SOSView: View {
    @State private var triggered = false
    @State private var loading = false
    @State private var showConfirm = false

    let sosSymptoms = [
        "Severe chest pain",
        "Difficulty breathing",
        "High fever above 101°F",
        "Severe vomiting",
        "Loss of consciousness",
        "Sudden severe headache"
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {

                    // SOS button
                    if triggered {
                        VStack(spacing: 12) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 64))
                                .foregroundColor(.green)
                            Text("Alert Sent")
                                .font(.title.bold())
                            Text("Your doctor has been notified.\nIf life-threatening, call 112 now.")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(28)
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(16)
                    } else {
                        Button {
                            showConfirm = true
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(Color.red)
                                    .frame(width: 200, height: 200)
                                    .shadow(
                                        color: .red.opacity(0.45),
                                        radius: 20
                                    )
                                VStack(spacing: 6) {
                                    Image(systemName: "sos.circle.fill")
                                        .font(.system(size: 48))
                                        .foregroundColor(.white)
                                    Text("TAP FOR SOS")
                                        .font(.headline.bold())
                                        .foregroundColor(.white)
                                    Text("Alerts your doctor")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.8))
                                }
                            }
                        }
                        .disabled(loading)
                        .overlay(
                            loading
                                ? ProgressView()
                                    .tint(.white)
                                : nil
                        )
                    }

                    // Call 112 button
                    Button {
                        if let url = URL(string: "tel://112") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("Call 112 — Emergency Services",
                              systemImage: "phone.fill")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red)
                            .cornerRadius(12)
                    }

                    // Symptom list
                    VStack(alignment: .leading, spacing: 10) {
                        Text("GO TO ER IMMEDIATELY IF YOU HAVE:")
                            .font(.caption.bold())
                            .foregroundColor(.secondary)
                        ForEach(sosSymptoms, id: \.self) { s in
                            Label(s, systemImage: "exclamationmark.triangle.fill")
                                .font(.subheadline)
                                .foregroundColor(.red)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.06), radius: 4, y: 1)

                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Emergency")
            .confirmationDialog(
                "Send SOS Alert?",
                isPresented: $showConfirm,
                titleVisibility: .visible
            ) {
                Button("YES — Send SOS Alert", role: .destructive) {
                    Task { await sendSOS() }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will alert your doctor immediately.")
            }
        }
    }

    func sendSOS() async {
        loading = true
        _ = try? await APIService.shared.triggerSOS()
        triggered = true
        loading = false
    }
}
