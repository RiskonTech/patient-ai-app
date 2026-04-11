//
//  DischargeProfileView.swift
//  PatientAI
//
//  Created by Nandinee on 10/04/26.
//

import SwiftUI
import PhotosUI

struct DischargeProfileView: View {
    @AppStorage("profileId") private var savedProfileId: Int = 0
    @State private var step = 1
    
    // Step 1 fields
    @State private var patientName = ""
    @State private var age = ""
    @State private var dischargeDate = Date()
    @State private var conditionDescription = ""
    @State private var surgeryPerformed = false
    @State private var mobilityStatus = "walking_independently"
    @State private var gender = "female"
    @State private var primaryCondition = ""
    @State private var conditionType = "chronic_disease"
    
    // Step 2 fields
    @State private var medications: [MedicationItem] = []
    @State private var manualMedName = ""
    @State private var manualMedDose = ""
    
    @State private var saving = false
    @State private var errorMessage: String?
    var onComplete: () -> Void
    
    let mobilityOptions = [
        ("walking_independently", "Walking independently"),
        ("using_support", "Using support / walker"),
        ("wheelchair", "Wheelchair"),
        ("bed_bound", "Mostly bed-bound")
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if step == 1 {
                        stepOneView
                    } else {
                        stepTwoView
                    }
                }
                .padding()
            }
            .navigationTitle(step == 1 ? "Your discharge profile" : "Your medications")
            .navigationBarTitleDisplayMode(.large)
            .background(Color(.systemGroupedBackground))
        }
        .onAppear {
            // Pre-fill name if available from past records
        }
    }
    var stepTwoView: some View {
        VStack(spacing: 20) {
            Text("Step 2 of 2 · Your medications")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            PrescriptionScannerView(medications: $medications)

            if let err = errorMessage {
                Text(err).font(.caption).foregroundColor(.red)
            }

            Button {
                Task { await saveProfile() }
            } label: {
                HStack {
                    if saving {
                        ProgressView().tint(.white)
                    } else {
                        Text("Save & Start →")
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
                .font(.headline)
            }
            .disabled(saving)

            Button {
                step = 1
            } label: {
                Text("← Back")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
    }
    
    // MARK: - Step 1
    var stepOneView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Step 1 of 2 · Helps personalise your daily check-ins")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Group {
                fieldCard(label: "Your name") {
                    TextField("e.g. Nandinee Sharma", text: $patientName)
                        .textContentType(.name)
                }
                fieldCard(label: "Age") {
                    TextField("e.g. 41", text: $age)
                        .keyboardType(.numberPad)
                }
                fieldCard(label: "Condition / reason you were in hospital") {
                    TextField("e.g. Type 2 diabetes and hypertension", text: $conditionDescription, axis: .vertical)
                        .lineLimit(2...4)
                }
                fieldCard(label: "Discharge date") {
                    DatePicker("", selection: $dischargeDate, displayedComponents: .date)
                        .labelsHidden()
                }
            }
            
            fieldCard(label: "Was surgery performed?") {
                Toggle("Surgery was performed", isOn: $surgeryPerformed)
                    .tint(.blue)
            }
            
            fieldCard(label: "Gender") {
                Picker("Gender", selection: $gender) {
                    Text("Female").tag("female")
                    Text("Male").tag("male")
                    Text("Other").tag("other")
                }
                .pickerStyle(.segmented)
            }

            fieldCard(label: "Condition type") {
                Picker("Condition type", selection: $conditionType) {
                    Text("Post-surgery").tag("post_surgery")
                    Text("Chronic disease").tag("chronic_disease")
                    Text("Cardiac").tag("cardiac")
                    Text("Fracture").tag("fracture")
                    Text("Elderly care").tag("elderly_care")
                    Text("Other").tag("other")
                }
                .pickerStyle(.menu)
            }
            
            fieldCard(label: "Current mobility") {
                VStack(spacing: 8) {
                    ForEach(mobilityOptions, id: \.0) { value, label in
                        Button {
                            mobilityStatus = value
                        } label: {
                            HStack {
                                Text(label)
                                    .font(.subheadline)
                                    .foregroundColor(.primary)
                                Spacer()
                                if mobilityStatus == value {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.blue)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            
            if let err = errorMessage {
                Text(err).font(.caption).foregroundColor(.red)
            }
            
            Button {
                if patientName.isEmpty || conditionDescription.isEmpty {
                    errorMessage = "Please fill in your name and condition."
                } else {
                    errorMessage = nil
                    step = 2
                }
            } label: {
                Text("Continue →")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .font(.headline)
            }
        }
    }
    

    // MARK: - Prescription Scanner View (replaces manual med entry)

    struct PrescriptionScannerView: View {
        @Binding var medications: [MedicationItem]
        @State private var showCamera = false
        @State private var showPhotoPicker = false
        @State private var selectedPhoto: PhotosPickerItem?
        @State private var scanning = false
        @State private var scanError: String?
        @State private var rawText: String?
        @State private var showRawText = false
        
        var body: some View {
            VStack(alignment: .leading, spacing: 16) {
                
                // Header
                HStack {
                    Image(systemName: "doc.text.viewfinder")
                        .font(.title2)
                        .foregroundColor(.blue)
                    Text("Prescription Scanner")
                        .font(.headline)
                }
                
                Text("Take a photo of the prescription or upload from your gallery. We'll extract the medicines automatically.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                // Scan buttons
                HStack(spacing: 12) {
                    Button {
                        showCamera = true
                    } label: {
                        Label("Camera", systemImage: "camera.fill")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label("Gallery", systemImage: "photo.on.rectangle")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(.systemGray5))
                            .foregroundColor(.primary)
                            .cornerRadius(10)
                    }
                }
                
                // Loading state
                if scanning {
                    HStack(spacing: 12) {
                        ProgressView()
                        Text("Reading prescription…")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                }
                
                // Error
                if let err = scanError {
                    HStack {
                        Image(systemName: "exclamationmark.circle")
                            .foregroundColor(.red)
                        Text(err)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                // Extracted medications list
                if !medications.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Extracted medications (\(medications.count))")
                                .font(.subheadline.bold())
                            Spacer()
                            Button("Clear") {
                                medications = []
                            }
                            .font(.caption)
                            .foregroundColor(.red)
                        }
                        
                        ForEach(medications.indices, id: \.self) { i in
                            MedicationRow(medication: $medications[i], onDelete: {
                                medications.remove(at: i)
                            })
                        }
                        
                        // Add manual override
                        Button {
                            medications.append(MedicationItem(name: "", dose: "", frequency: ""))
                        } label: {
                            Label("Add medication manually", systemImage: "plus.circle")
                                .font(.caption)
                                .foregroundColor(.blue)
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.05), radius: 4)
                } else if !scanning {
                    // Empty state with manual add
                    Button {
                        medications.append(MedicationItem(name: "", dose: "", frequency: ""))
                    } label: {
                        Label("Add medication manually instead", systemImage: "plus.circle")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Show raw OCR text toggle
                if let raw = rawText, !raw.isEmpty {
                    Button {
                        showRawText.toggle()
                    } label: {
                        Label(showRawText ? "Hide raw text" : "Show raw OCR text", systemImage: "text.magnifyingglass")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    if showRawText {
                        Text(raw)
                            .font(.system(.caption2, design: .monospaced))
                            .padding(8)
                            .background(Color(.systemGray6))
                            .cornerRadius(6)
                    }
                }
            }
            .fullScreenCover(isPresented: $showCamera) {
                CameraView { image in
                    showCamera = false
                    if let img = image {
                        Task { await scanImage(img) }
                    }
                }
            }
            .onChange(of: selectedPhoto) { newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        await scanImage(image)
                    }
                }
            }
        }
        
        func resizeImage(_ image: UIImage, maxDimension: CGFloat = 1024) -> UIImage {
            let size = image.size
            let ratio = min(maxDimension / size.width, maxDimension / size.height)
            if ratio >= 1 { return image }
            let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)
            UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
            image.draw(in: CGRect(origin: .zero, size: newSize))
            let resized = UIGraphicsGetImageFromCurrentImageContext()!
            UIGraphicsEndImageContext()
            return resized
        }

        func scanImage(_ image: UIImage) async {
            scanning = true
            scanError = nil

            let resized = resizeImage(image, maxDimension: 1024)
            guard let imageData = resized.jpegData(compressionQuality: 0.4) else {
                scanError = "Could not process image"
                scanning = false
                return
            }

            // Strip newlines — macOS base64 adds them, breaks JSON
            let base64String = imageData.base64EncodedString(options: [])

            do {
                let result = try await APIService.shared.extractPrescription(imageBase64: base64String)
                rawText = result.rawText

                if result.medications.isEmpty {
                    scanError = "No medications found. Try a clearer photo or add manually below."
                } else {
                    medications = result.medications
                }
            } catch {
                scanError = "Scan failed: \(error.localizedDescription)"
            }

            scanning = false
        }
        

    }

    // MARK: - Editable medication row

    struct MedicationRow: View {
        @Binding var medication: MedicationItem
        var onDelete: () -> Void
        
        var body: some View {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    TextField("Medicine name", text: $medication.name)
                        .font(.subheadline.bold())
                    HStack(spacing: 8) {
                        TextField("Dose (e.g. 500mg)", text: $medication.dose)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("·")
                            .foregroundColor(.secondary)
                        TextField("Frequency", text: $medication.frequency)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Button(action: onDelete) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.red.opacity(0.7))
                }
            }
            .padding(10)
            .background(Color(.systemGray6))
            .cornerRadius(8)
        }
    }

    // MARK: - Camera View

    struct CameraView: UIViewControllerRepresentable {
        var onCapture: (UIImage?) -> Void
        
        func makeUIViewController(context: Context) -> UIImagePickerController {
            let picker = UIImagePickerController()
            picker.sourceType = .camera
            picker.delegate = context.coordinator
            return picker
        }
        
        func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
        
        func makeCoordinator() -> Coordinator {
            Coordinator(onCapture: onCapture)
        }
        
        class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
            var onCapture: (UIImage?) -> Void
            init(onCapture: @escaping (UIImage?) -> Void) { self.onCapture = onCapture }
            
            func imagePickerController(_ picker: UIImagePickerController,
                                       didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
                onCapture(info[.originalImage] as? UIImage)
            }
            
            func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
                onCapture(nil)
            }
        }
    }
    
    // MARK: - Helpers
    func fieldCard<Content: View>(label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            content()
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
    
    func saveProfile() async {
        saving = true
        errorMessage = nil
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        
        let request = CreateProfileRequest(
            patientName: patientName,
            age: Int(age) ?? 0,
            gender: gender,
            dischargeDate: formatter.string(from: dischargeDate),
            primaryCondition: conditionDescription,
            conditionType: conditionType,
            mobilityStatus: mobilityStatus,
            surgicalSite: nil,
            allergies: [],
            medications: medications.map {
                MedicationItemRequest(drugName: $0.name, dose: $0.dose, frequency: $0.frequency)
            },
            followUpDate: nil,
            emergencyContact: nil
        )
        
        do {
            let response = try await APIService.shared.createProfile(request)
            savedProfileId = response.profileId
            saving = false
            onComplete()
        } catch {
            errorMessage = "Failed to save: \(error.localizedDescription)"
            saving = false
        }
    }
}
