//
//  HomeView.swift
//  PatientAI
//
//  Created by Nandinee on 08/04/26.
//

import SwiftUI

struct HomeView: View {
    @State private var checkin: CheckinResponse?
    @State private var riskData: RiskData?
    @State private var loading = true

    var firstName: String {
        checkin?.patientName.components(separatedBy: " ").first ?? "there"
    }

    var riskColor: Color {
        switch riskData?.level {
        case "HIGH":   return .red
        case "MEDIUM": return .orange
        default:       return .green
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {

                    // Header
                    ZStack(alignment: .bottomLeading) {
                        Color.blue.ignoresSafeArea(edges: .top)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Hello, \(firstName) 👋")
                                .font(.title.bold())
                                .foregroundColor(.white)
                            Text(Date.now.formatted(.dateTime
                                .weekday(.wide)
                                .day()
                                .month(.wide)))
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                        .padding(.top, 8)
                    }
                    .frame(maxWidth: .infinity)

                    VStack(spacing: 16) {

                        // Risk card
                        if let risk = riskData {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("HEALTH STATUS")
                                        .font(.caption.bold())
                                        .foregroundColor(.secondary)
                                    Text("\(risk.level ?? "UNKNOWN") RISK")
                                        .font(.title2.bold())
                                        .foregroundColor(riskColor)
                                    Text("Score: \(Int(risk.score ?? 0))/100")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                    if let rate = risk.adherenceRate {
                                        Text("Medication adherence: \(Int(rate))%")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                Spacer()
                                Circle()
                                    .fill(riskColor.opacity(0.15))
                                    .frame(width: 60, height: 60)
                                    .overlay(
                                        Text("\(Int(risk.score ?? 0))")
                                            .font(.headline.bold())
                                            .foregroundColor(riskColor)
                                    )
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(riskColor, lineWidth: 2)
                                    .padding(.leading, -2),
                                alignment: .leading
                            )
                            .shadow(color: .black.opacity(0.06),
                                    radius: 6, y: 2)
                        }

                        // Check-in card
                        VStack(alignment: .leading, spacing: 12) {
                            Text("TODAY'S CHECK-IN")
                                .font(.caption.bold())
                                .foregroundColor(.secondary)

                            if loading {
                                ProgressView()
                                    .frame(maxWidth: .infinity)
                                    .padding()
                            } else {
                                Text(checkin?.checkinMessage ??
                                     "Good day! How are you feeling?")
                                    .font(.body)
                                    .foregroundColor(.primary)
                                    .lineSpacing(4)
                            }

                            NavigationLink(destination: ChatView()) {
                                HStack {
                                    Spacer()
                                    Text("Reply to check-in →")
                                        .font(.subheadline.bold())
                                    Spacer()
                                }
                                .padding(.vertical, 12)
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.06),
                                radius: 6, y: 2)

                        // Quick actions grid
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            NavigationLink(destination: MedicationsView()) {
                                QuickActionCard(
                                    icon: "💊", label: "Medications"
                                )
                            }
                            NavigationLink(destination: ChatView()) {
                                QuickActionCard(
                                    icon: "💬", label: "Chat"
                                )
                            }
                            NavigationLink(destination: ProfileView()) {
                                QuickActionCard(
                                    icon: "👤", label: "My Profile"
                                )
                            }
                            NavigationLink(destination: SOSView()) {
                                QuickActionCard(
                                    icon: "🚨", label: "SOS",
                                    background: Color.red.opacity(0.08)
                                )
                            }
                        }
                    }
                    .padding(16)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarHidden(true)
        }
        .task { await loadData() }
    }

    func loadData() async {
        async let checkinTask = APIService.shared.fetchDailyCheckin(day: 1)
        async let riskTask = APIService.shared.fetchRiskData()

        checkin = try? await checkinTask
        let detail = try? await riskTask
        riskData = detail?.latestRisk
        loading = false
    }
}

struct QuickActionCard: View {
    let icon: String
    let label: String
    var background: Color = Color(.systemBackground)

    var body: some View {
        VStack(spacing: 8) {
            Text(icon).font(.largeTitle)
            Text(label)
                .font(.subheadline.bold())
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(background)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.06), radius: 6, y: 2)
    }
}
