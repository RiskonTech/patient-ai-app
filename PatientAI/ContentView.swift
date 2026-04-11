//
//  ContentView.swift
//  PatientAI
//
//  Created by Nandinee on 08/04/26.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("profileId") private var savedProfileId: Int = 0
    @AppStorage("checkinDismissedToday") private var checkinDismissedToday: String = ""
    @State private var showCheckin = false
    
    var todayString: String {
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
        return f.string(from: Date())
    }
    
    var shouldShowCheckin: Bool {
        savedProfileId > 0 && checkinDismissedToday != todayString
    }
    
    var body: some View {
        Group {
            if savedProfileId == 0 {
                DischargeProfileView {
                    checkinDismissedToday = "" // reset so check-in fires immediately
                }
            } else {
                mainTabView
                    .onAppear {
                        let hour = Calendar.current.component(.hour, from: Date())
                        if shouldShowCheckin && hour >= 6 {
                            showCheckin = true
                        }
                    }
                    .onChange(of: savedProfileId) { newId in
                        // Fires when onboarding completes — show check-in right away
                        if newId > 0 {
                            showCheckin = true
                        }
                    }
                    .sheet(isPresented: $showCheckin, onDismiss: {
                        checkinDismissedToday = todayString
                    }) {
                        DailyCheckinView(profileId: savedProfileId)
                    }
            }
        }
    }
    var mainTabView: some View {
        TabView {
            HomeView()
                .tabItem { Label("Home", systemImage: "house.fill") }
            MedicationsView()
                .tabItem { Label("Medications", systemImage: "pills.fill") }
            ChatView()
                .tabItem { Label("Chat", systemImage: "message.fill") }
            PrescriptionUploadView()
                .tabItem { Label("Rx Upload", systemImage: "doc.text.viewfinder") }
            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.fill") }
            SOSView()
                .tabItem { Label("SOS", systemImage: "sos.circle.fill") }
        }
        .tint(.blue)
    }
}
