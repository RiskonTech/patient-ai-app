//
//  MedicationsView.swift
//  PatientAI
//
//  Created by Nandinee on 08/04/26.
//

import SwiftUI

struct MedicationsView: View {
    @AppStorage("profileId") private var savedProfileId: Int = 0
    @State private var medications: [Medication] = []
    @State private var loading = true
    @State private var confirmed: Set<String> = []
    @State private var alertMessage: String?
    @State private var showAlert = false

    let slots = [
        ("08:00", "🌅 Morning"),
        ("14:00", "☀️ Afternoon"),
        ("21:00", "🌙 Night")
    ]
    
    struct MedCard: View {
        let med: Medication
        let slot: String
        let isDone: Bool
        let onConfirm: () async -> Void

        var body: some View {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(med.drugName)
                        .font(.headline)
                    Text(med.dose)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text(med.frequency)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Button {
                    guard !isDone else { return }
                    Task { await onConfirm() }
                } label: {
                    Text(isDone ? "✓ Taken" : "Confirm")
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(isDone ? Color.green : Color.blue)
                        .cornerRadius(8)
                }
                .disabled(isDone)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .opacity(isDone ? 0.6 : 1.0)
            .shadow(color: .black.opacity(0.06), radius: 4, y: 1)
            .padding(.horizontal)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if loading {
                    ProgressView("Loading medications...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if medications.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "pills.fill")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary)
                        Text("No medications found")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Your scanned medications will appear here.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            ForEach(slots, id: \.0) { slot, label in
                                let slotMeds = medications.filter {
                                    $0.timing.contains(slot)
                                }
                                if !slotMeds.isEmpty {
                                    VStack(alignment: .leading, spacing: 10) {
                                        Text(label)
                                            .font(.headline)
                                            .foregroundColor(.secondary)
                                            .padding(.horizontal)

                                        ForEach(slotMeds) { med in
                                            MedCard(
                                                med: med,
                                                slot: slot,
                                                isDone: confirmed.contains("\(med.drugName)-\(slot)")
                                            ) {
                                                await confirm(med: med, slot: slot)
                                            }
                                        }
                                    }
                                }
                            }
                            
                            // Show meds that have no timing slot too
                            let unslottedMeds = medications.filter { med in
                                !slots.contains(where: { med.timing.contains($0.0) })
                            }
                            if !unslottedMeds.isEmpty {
                                VStack(alignment: .leading, spacing: 10) {
                                    Text("💊 Other")
                                        .font(.headline)
                                        .foregroundColor(.secondary)
                                        .padding(.horizontal)
                                    ForEach(unslottedMeds) { med in
                                        MedCard(
                                            med: med,
                                            slot: "other",
                                            isDone: confirmed.contains("\(med.drugName)-other")
                                        ) {
                                            await confirm(med: med, slot: "other")
                                        }
                                    }
                                }
                            }
                            
                            Spacer(minLength: 32)
                        }
                        .padding(.top, 16)
                    }
                }
            }
            .navigationTitle("Today's Medications")
            .background(Color(.systemGroupedBackground))
            .alert(alertMessage ?? "", isPresented: $showAlert) {
                Button("OK", role: .cancel) {}
            }
        }
        .task { await load() }
    }

    func load() async {
        loading = true
        print("[DEBUG] Loading meds for profileId: \(savedProfileId)")
        medications = (try? await APIService.shared.fetchMedications(profileId: savedProfileId)) ?? []
        print("[DEBUG] Loaded \(medications.count) medications")
        loading = false
    }

    func confirm(med: Medication, slot: String) async {
        let key = "\(med.drugName)-\(slot)"
        try? await APIService.shared.confirmMedication(
            drugName: med.drugName,
            timeSlot: slot,
            confirmed: true
        )
        confirmed.insert(key)
        alertMessage = "\(med.drugName) marked as taken ✓"
        showAlert = true
    }
}
