//
//  ChatView.swift
//  PatientAI
//
//  Created by Nandinee on 08/04/26.
//

import SwiftUI

struct ChatMessage: Identifiable {
    let id = UUID()
    let role: String   // "user" or "assistant"
    let text: String
    let severity: String?
    let escalated: Bool
}

struct ChatView: View {
    @State private var messages: [ChatMessage] = [
        ChatMessage(
            role: "assistant",
            text: "Hello! How are you feeling today? Tell me anything on your mind.",
            severity: nil,
            escalated: false
        )
    ]
    @State private var input = ""
    @State private var loading = false
    @State private var sessionId: String?

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(messages) { msg in
                            MessageBubble(message: msg)
                                .id(msg.id)
                        }
                        if loading {
                            HStack {
                                ProgressView()
                                    .padding(.horizontal)
                                Text("PatientAI is responding...")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Spacer()
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding()
                }
                .onChange(of: messages.count) { _ in
                    withAnimation {
                        proxy.scrollTo(messages.last?.id)
                    }
                }
            }

            Divider()

            HStack(spacing: 10) {
                TextField("How are you feeling?", text: $input, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(1...4)

                Button {
                    Task { await send() }
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(
                            input.trimmingCharacters(
                                in: .whitespaces
                            ).isEmpty ? .gray : .blue
                        )
                }
                .disabled(
                    input.trimmingCharacters(in: .whitespaces).isEmpty
                    || loading
                )
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(Color(.systemBackground))
        }
        .navigationTitle("Daily Check-in")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground))
    }

    func send() async {
        let text = input.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty, !loading else { return }

        input = ""
        loading = true
        messages.append(ChatMessage(
            role: "user", text: text,
            severity: nil, escalated: false
        ))

        do {
            let response = try await APIService.shared.sendChatMessage(
                message: text,
                sessionId: sessionId,
                day: 1
            )
            if sessionId == nil { sessionId = response.sessionId }
            messages.append(ChatMessage(
                role: "assistant",
                text: response.response,
                severity: response.severity,
                escalated: response.escalated
            ))
        } catch {
            messages.append(ChatMessage(
                role: "assistant",
                text: "Sorry, I couldn't connect. Please try again.",
                severity: nil, escalated: false
            ))
        }
        loading = false
    }
}

struct MessageBubble: View {
    let message: ChatMessage

    var isUser: Bool { message.role == "user" }

    var severityLabel: String {
        switch message.severity {
        case "NORMAL":         return "✓ normal"
        case "MONITOR":        return "⚡ monitoring"
        case "CONTACT_DOCTOR": return "📞 contact doctor"
        case "IMMEDIATE_ER":   return "🚨 emergency"
        default: return ""
        }
    }

    var body: some View {
        HStack {
            if isUser { Spacer(minLength: 60) }

            VStack(alignment: isUser ? .trailing : .leading, spacing: 4) {
                if message.escalated {
                    Text("⚠️ URGENT")
                        .font(.caption.bold())
                        .foregroundColor(.red)
                }

                Text(message.text)
                    .font(.body)
                    .foregroundColor(
                        message.escalated ? .red :
                        isUser ? .white : .primary
                    )
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        message.escalated
                            ? Color.red.opacity(0.12)
                            : isUser
                                ? Color.blue
                                : Color(.systemBackground)
                    )
                    .cornerRadius(18)
                    .overlay(
                        message.escalated
                            ? RoundedRectangle(cornerRadius: 18)
                                .stroke(Color.red, lineWidth: 1.5)
                            : nil
                    )
                    .shadow(
                        color: .black.opacity(isUser ? 0 : 0.06),
                        radius: 4, y: 1
                    )

                if !message.escalated,
                   let sev = message.severity,
                   !isUser, !sev.isEmpty {
                    Text(severityLabel)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 6)
                }
            }

            if !isUser { Spacer(minLength: 60) }
        }
    }
}
