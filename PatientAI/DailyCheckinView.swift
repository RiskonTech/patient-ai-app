import SwiftUI

struct DailyCheckinView: View {
    let profileId: Int
    @State private var checkin: GenerateCheckinResponse?
    @State private var answers: [String: Any] = [:]
    @State private var loading = true
    @State private var submitting = false
    @State private var submitted = false
    @State private var errorMessage: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if loading {
                    VStack(spacing: 16) {
                        ProgressView()
                        Text("Preparing your check-in…")
                            .font(.subheadline).foregroundColor(.secondary)
                    }
                } else if submitted {
                    thankYouView
                } else if let c = checkin {
                    if c.alreadyCompleted {
                        alreadyDoneView
                    } else {
                        questionListView(c)
                    }
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 40)).foregroundColor(.orange)
                        Text(errorMessage ?? "Could not load check-in")
                            .font(.subheadline).foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        Button("Try again") { Task { await load() } }
                    }.padding()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Daily check-in")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .task { await load() }
    }

    var thankYouView: some View {
        VStack(spacing: 16) {
            Image(systemName: "heart.fill")
                .font(.system(size: 56)).foregroundColor(.pink)
            Text("Thank you!").font(.title2.bold())
            Text("Your responses have been recorded.")
                .font(.subheadline).foregroundColor(.secondary)
            Button("Close") { dismiss() }
                .padding(.top, 8)
        }.padding()
    }

    var alreadyDoneView: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 56)).foregroundColor(.green)
            Text("Already checked in today").font(.title3.bold())
            Text("Come back tomorrow morning")
                .font(.subheadline).foregroundColor(.secondary)
            Button("Close") { dismiss() }
        }.padding()
    }

    func questionListView(_ response: GenerateCheckinResponse) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Day \(response.dayNumber) check-in")
                            .font(.headline)
                        Text("\(response.questions.count) questions")
                            .font(.caption).foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)

                ForEach(response.questions) { q in
                    questionCard(q)
                }

                Button {
                    Task { await submit(checkinId: response.checkinId) }
                } label: {
                    Group {
                        if submitting {
                            HStack {
                                ProgressView().tint(.white)
                                Text("Submitting…").padding(.leading, 8)
                            }
                        } else {
                            Text("Submit check-in")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(submitting ? Color.gray : Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .font(.headline)
                }
                .disabled(submitting)
            }
            .padding()
        }
    }

    @ViewBuilder
    func questionCard(_ q: CheckinQuestion) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(q.question)
                .font(.subheadline.weight(.medium))

            switch q.type {
            case "scale":
                scaleInput(q)
            case "mcq":
                mcqInput(q)
            case "free_text":
                freeTextInput(q)
            default:
                EmptyView()
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }

    @ViewBuilder
    func scaleInput(_ q: CheckinQuestion) -> some View {
        let minVal = q.scaleMin ?? 1
        let maxVal = q.scaleMax ?? 10

        VStack(spacing: 8) {
            HStack(spacing: 4) {
                ForEach(minVal...maxVal, id: \.self) { val in
                    Button {
                        answers[q.id] = val
                    } label: {
                        Text("\(val)")
                            .font(.caption2.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(answers[q.id] as? Int == val ? Color.blue : Color(.secondarySystemBackground))
                            .foregroundColor(answers[q.id] as? Int == val ? .white : .secondary)
                            .cornerRadius(6)
                    }
                }
            }
            HStack {
                Text(q.scaleLowLabel ?? "Low")
                    .font(.caption2).foregroundColor(.secondary)
                Spacer()
                Text(q.scaleHighLabel ?? "High")
                    .font(.caption2).foregroundColor(.secondary)
            }
        }
    }

    @ViewBuilder
    func mcqInput(_ q: CheckinQuestion) -> some View {
        VStack(spacing: 6) {
            ForEach(q.options ?? [], id: \.self) { option in
                Button {
                    answers[q.id] = option
                } label: {
                    HStack {
                        Text(option)
                            .font(.subheadline)
                            .foregroundColor(answers[q.id] as? String == option ? .blue : .primary)
                        Spacer()
                        if answers[q.id] as? String == option {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(.blue)
                        }
                    }
                    .padding(.horizontal, 12).padding(.vertical, 10)
                    .background(answers[q.id] as? String == option ? Color.blue.opacity(0.1) : Color(.secondarySystemBackground))
                    .cornerRadius(8)
                }
            }
        }
    }

    @ViewBuilder
    func freeTextInput(_ q: CheckinQuestion) -> some View {
        TextField("Type your response…", text: Binding(
            get: { answers[q.id] as? String ?? "" },
            set: { answers[q.id] = $0 }
        ), axis: .vertical)
        .lineLimit(3...5)
        .padding(10)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(8)
    }

    func load() async {
        loading = true
        errorMessage = nil
        do {
            checkin = try await APIService.shared.generateCheckin(profileId: profileId)
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    func submit(checkinId: Int) async {
        submitting = true
        do {
            _ = try await APIService.shared.submitCheckin(checkinId: checkinId, answers: answers)
            submitted = true
        } catch {
            errorMessage = "Submit failed: \(error.localizedDescription)"
        }
        submitting = false
    }
}
