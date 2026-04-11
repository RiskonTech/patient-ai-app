//
//  ProfileView.swift
//  PatientAI
//
//  Created by Nandinee on 08/04/26.
//

import SwiftUI

struct ProfileView: View {
    @State private var profile: PatientProfile?
    @State private var loading = true

    var initials: String {
        guard let name = profile?.patientName else { return "P" }
        return name.components(separatedBy: " ")
            .compactMap { $0.first.map(String.init) }
            .prefix(2)
            .joined()
    }

    var body: some View {
        NavigationStack {
            Group {
                if loading {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let profile {
                    ScrollView {
                        VStack(spacing: 0) {

                            // Avatar header
                            ZStack {
                                Color.blue.ignoresSafeArea(edges: .top)
                                VStack(spacing: 8) {
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 80, height: 80)
                                        .overlay(
                                            Text(initials)
                                                .font(.title.bold())
                                                .foregroundColor(.blue)
                                        )
                                    Text(profile.patientName)
                                        .font(.title2.bold())
                                        .foregroundColor(.white)
                                }
                                .padding(.vertical, 24)
                            }
                            .frame(maxWidth: .infinity)

                            VStack(spacing: 16) {

                                // Diagnoses
                                if !profile.diagnoses.isEmpty {
                                    ProfileSection(title: "Diagnoses") {
                                        ForEach(profile.diagnoses) { d in
                                            HStack(alignment: .top, spacing: 8) {
                                                Text(d.type)
                                                    .font(.caption.bold())
                                                    .padding(.horizontal, 6)
                                                    .padding(.vertical, 2)
                                                    .background(
                                                        d.type == "primary"
                                                            ? Color.blue.opacity(0.12)
                                                            : Color.purple.opacity(0.12)
                                                    )
                                                    .cornerRadius(4)
                                                Text(d.description)
                                                    .font(.subheadline)
                                                    .foregroundColor(.primary)
                                            }
                                            .padding(.vertical, 2)
                                        }
                                    }
                                }

                                // Vitals
                                if !profile.vitals.isEmpty {
                                    ProfileSection(title: "Vitals at discharge") {
                                        ForEach(profile.vitals) { v in
                                            HStack {
                                                Text(v.name)
                                                    .font(.subheadline)
                                                    .foregroundColor(.secondary)
                                                Spacer()
                                                Text(v.value)
                                                    .font(.subheadline.bold())
                                            }
                                            Divider()
                                        }
                                    }
                                }

                                // Follow-up
                                if let f = profile.followup,
                                   let date = f.appointmentDate {
                                    ProfileSection(title: "Next appointment") {
                                        Label(
                                            date + (f.appointmentTime.map { " at \($0)" } ?? ""),
                                            systemImage: "calendar"
                                        )
                                        .font(.subheadline)
                                        if let doc = f.physician {
                                            Label(doc, systemImage: "stethoscope")
                                                .font(.subheadline)
                                        }
                                    }
                                }

                                // SOS symptoms
                                if !profile.sosSymptoms.isEmpty {
                                    ProfileSection(title: "Go to ER if you have") {
                                        ForEach(profile.sosSymptoms, id: \.self) { s in
                                            Label(s, systemImage: "exclamationmark.triangle.fill")
                                                .font(.subheadline)
                                                .foregroundColor(.red)
                                                .padding(.vertical, 1)
                                        }
                                    }
                                }

                            }
                            .padding(16)
                        }
                    }
                    .background(Color(.systemGroupedBackground))
                } else {
                    Text("Could not load profile.")
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("My Profile")
            .navigationBarTitleDisplayMode(.inline)
        }
        .task {
            profile = try? await APIService.shared.fetchProfile()
            loading = false
        }
    }
}

struct ProfileSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title.uppercased())
                .font(.caption.bold())
                .foregroundColor(.secondary)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.06), radius: 4, y: 1)
    }
}
