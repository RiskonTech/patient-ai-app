//
//  PrescriptionUploadView.swift
//  PatientAI
//
//  Created by Nandinee on 10/04/26.
//

import SwiftUI
import PhotosUI

struct PrescriptionUploadView: View {
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var capturedImage: UIImage?
    @State private var showCamera = false
    @State private var uploadState: UploadState = .idle
    @State private var uploadResult: PrescriptionUploadResponse?
    @State private var errorMessage: String?

    enum UploadState {
        case idle, uploading, success, failed
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    // Image preview or placeholder
                    Group {
                        if let img = capturedImage {
                            Image(uiImage: img)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 280)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .shadow(radius: 6)
                        } else {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.secondarySystemBackground))
                                .frame(height: 200)
                                .overlay(
                                    VStack(spacing: 8) {
                                        Image(systemName: "doc.text.viewfinder")
                                            .font(.system(size: 48))
                                            .foregroundColor(.secondary)
                                        Text("No prescription selected")
                                            .foregroundColor(.secondary)
                                    }
                                )
                        }
                    }
                    .padding(.horizontal)

                    // Source buttons
                    HStack(spacing: 16) {
                        Button {
                            showCamera = true
                        } label: {
                            Label("Take Photo", systemImage: "camera.fill")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }

                        PhotosPicker(
                            selection: $selectedPhoto,
                            matching: .images,
                            photoLibrary: .shared()
                        ) {
                            Label("From Library", systemImage: "photo.fill")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(.secondaryLabel))
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal)

                    // Upload button
                    if capturedImage != nil {
                        Button {
                            Task { await upload() }
                        } label: {
                            Group {
                                if uploadState == .uploading {
                                    HStack {
                                        ProgressView()
                                            .tint(.white)
                                        Text("Extracting medications...")
                                            .padding(.leading, 8)
                                    }
                                } else {
                                    Label("Extract Medications", systemImage: "wand.and.stars")
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(uploadState == .uploading ? Color.gray : Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                            .font(.headline)
                        }
                        .disabled(uploadState == .uploading)
                        .padding(.horizontal)
                    }

                    // Error banner
                    if let err = errorMessage {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.orange)
                            Text(err)
                                .font(.subheadline)
                                .foregroundColor(.primary)
                        }
                        .padding()
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(10)
                        .padding(.horizontal)
                    }

                    // Results
                    if let result = uploadResult {
                        ExtractionResultView(result: result)
                    }
                }
                .padding(.top)
            }
            .navigationTitle("Upload Prescription")
            .background(Color(.systemGroupedBackground))
            // Camera sheet
            .fullScreenCover(isPresented: $showCamera) {
                CameraView(image: $capturedImage)
                    .ignoresSafeArea()
            }
            // Photo picker handler
            .onChange(of: selectedPhoto) { newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let img = UIImage(data: data) {
                        capturedImage = img
                        uploadResult = nil
                        uploadState = .idle
                        errorMessage = nil
                    }
                }
            }
        }
    }

    func upload() async {
        guard let img = capturedImage,
              let jpeg = img.jpegData(compressionQuality: 0.85) else { return }

        uploadState = .uploading
        errorMessage = nil
        uploadResult = nil

        do {
            let result = try await APIService.shared.uploadPrescriptionImage(jpeg)
            uploadResult = result
            uploadState = .success
        } catch {
            errorMessage = "Upload failed: \(error.localizedDescription)"
            uploadState = .failed
        }
    }
}

// MARK: - Extraction Results View
struct ExtractionResultView: View {
    let result: PrescriptionUploadResponse

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            // Summary header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("✓ Extraction Complete")
                        .font(.headline)
                        .foregroundColor(.green)
                    Text("\(result.medicationsFound) medication(s) found")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
                if result.needsReviewCount > 0 {
                    Label("\(result.needsReviewCount) needs review", systemImage: "exclamationmark.circle.fill")
                        .font(.caption.bold())
                        .foregroundColor(.orange)
                }
            }
            .padding()
            .background(Color.green.opacity(0.08))
            .cornerRadius(10)

            // Medication cards
            Text("EXTRACTED MEDICATIONS")
                .font(.caption.bold())
                .foregroundColor(.secondary)

            ForEach(result.medications) { med in
                ExtractedMedCard(med: med)
            }

            // Raw OCR text (collapsible)
            DisclosureGroup("Raw OCR text") {
                Text(result.rawOcrText.isEmpty ? "No text extracted" : result.rawOcrText)
                    .font(.system(.caption, design: .monospaced))
                    .foregroundColor(.secondary)
                    .padding(8)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(8)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(10)
        }
        .padding(.horizontal)
    }
}

// MARK: - Individual Extracted Med Card
struct ExtractedMedCard: View {
    let med: NormalizedMedication

    var confidenceColor: Color {
        if med.normalizationConfidence >= 90 { return .green }
        if med.normalizationConfidence >= 70 { return .orange }
        return .red
    }

    var timingDisplay: String {
        med.timing.map { slot in
            ["08:00": "Morning", "14:00": "Afternoon", "21:00": "Night",
             "as_needed": "As needed"][slot] ?? slot
        }.joined(separator: " · ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(med.drugName)
                            .font(.headline)
                        if med.needsHumanReview {
                            Image(systemName: "exclamationmark.circle.fill")
                                .foregroundColor(.orange)
                                .font(.caption)
                        }
                    }
                    Text(med.dose)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    if !med.frequency.isEmpty {
                        Text(med.frequency)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                Spacer()
                // Confidence badge
                VStack(spacing: 2) {
                    Text("\(med.normalizationConfidence)%")
                        .font(.caption.bold())
                        .foregroundColor(confidenceColor)
                    Text("confidence")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }

            // Timing chips
            if !timingDisplay.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "clock")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(timingDisplay)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            // OCR correction note
            if let original = med.originalOcrName,
               original.lowercased() != med.drugName.lowercased() {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.caption2)
                        .foregroundColor(.orange)
                    Text("OCR read: \"\(original)\" → corrected to \"\(med.drugName)\"")
                        .font(.caption2)
                        .foregroundColor(.orange)
                }
            }

            // Review warning
            if med.needsHumanReview {
                HStack(spacing: 6) {
                    Image(systemName: "eye.fill")
                        .font(.caption)
                        .foregroundColor(.orange)
                    Text("Low confidence — please verify with your prescription")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
                .padding(6)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(6)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    med.needsHumanReview ? Color.orange.opacity(0.5) : Color.clear,
                    lineWidth: 1.5
                )
        )
        .shadow(color: .black.opacity(0.05), radius: 4, y: 1)
    }
}

// MARK: - Native Camera View (UIKit wrapper)
struct CameraView: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraView

        init(_ parent: CameraView) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController,
                                    didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let img = info[.originalImage] as? UIImage {
                parent.image = img
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
