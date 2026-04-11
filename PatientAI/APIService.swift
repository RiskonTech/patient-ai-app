//
//  APIService.swift
//  PatientAI
//
//  Created by Nandinee on 08/04/26.
//

//
//  APIService.swift
//  PatientAI
//
//  Created by Nandinee on 08/04/26.
//

import Foundation

// MARK: - Data Models

struct PatientProfile: Codable {
    let recordId: Int
    let patientName: String
    let diagnoses: [Diagnosis]
    let medications: [Medication]
    let vitals: [Vital]
    let followup: Followup?
    let sosSymptoms: [String]
    let monitorSymptoms: [String]

    enum CodingKeys: String, CodingKey {
        case recordId = "record_id"
        case patientName = "patient_name"
        case diagnoses, medications, vitals, followup
        case sosSymptoms = "sos_symptoms"
        case monitorSymptoms = "monitor_symptoms"
    }
}

struct Diagnosis: Codable, Identifiable {
    var id: UUID = UUID()
    let type: String
    let description: String
    let icdCode: String?

    enum CodingKeys: String, CodingKey {
        case type, description
        case icdCode = "icd_code"
    }
}

struct Medication: Codable, Identifiable {
    var id: UUID = UUID()
    let drugName: String
    let dose: String
    let frequency: String
    let timing: [String]
    let route: String

    enum CodingKeys: String, CodingKey {
        case drugName = "drug_name"
        case dose, frequency, timing, route
    }
}

struct Vital: Codable, Identifiable {
    var id: UUID = UUID()
    let name: String
    let value: String
}

struct Followup: Codable {
    let appointmentDate: String?
    let appointmentTime: String?
    let physician: String?
    let notes: [String]?

    enum CodingKeys: String, CodingKey {
        case appointmentDate = "appointment_date"
        case appointmentTime = "appointment_time"
        case physician, notes
    }
}

struct ChatResponse: Codable {
    let sessionId: String
    let response: String
    let severity: String
    let escalated: Bool

    enum CodingKeys: String, CodingKey {
        case sessionId = "session_id"
        case response, severity, escalated
    }
}

struct CheckinResponse: Codable {
    let patientName: String
    let day: Int
    let checkinMessage: String

    enum CodingKeys: String, CodingKey {
        case patientName = "patient_name"
        case day
        case checkinMessage = "checkin_message"
    }
}

struct RiskData: Codable {
    let score: Double?
    let level: String?
    let adherenceRate: Double?
    let escalations: Int?

    enum CodingKeys: String, CodingKey {
        case score, level
        case adherenceRate = "adherence_rate"
        case escalations
    }
}

struct DashboardPatientDetail: Codable {
    let latestRisk: RiskData?
    let alertCount: Int

    enum CodingKeys: String, CodingKey {
        case latestRisk = "latest_risk"
        case alertCount = "alert_count"
    }
}

struct MedicationListResponse: Codable {
    let medications: [Medication]
}

// MARK: - Prescription Upload Models
struct NormalizedMedication: Codable, Identifiable {
    var id: UUID = UUID()
    let drugName: String
    let dose: String
    let frequency: String
    let timing: [String]
    let route: String
    let normalizationConfidence: Int
    let needsHumanReview: Bool
    let originalOcrName: String?

    enum CodingKeys: String, CodingKey {
        case drugName = "drug_name"
        case dose, frequency, timing, route
        case normalizationConfidence = "normalization_confidence"
        case needsHumanReview = "needs_human_review"
        case originalOcrName = "original_ocr_name"
    }
}

struct PrescriptionUploadResponse: Codable {
    let success: Bool
    let recordId: Int?
    let patientName: String
    let doctorName: String
    let medicationsFound: Int
    let needsReviewCount: Int
    let medications: [NormalizedMedication]
    let rawOcrText: String
    let processedAt: String

    enum CodingKeys: String, CodingKey {
        case success
        case recordId = "record_id"
        case patientName = "patient_name"
        case doctorName = "doctor_name"
        case medicationsFound = "medications_found"
        case needsReviewCount = "needs_review_count"
        case medications
        case rawOcrText = "raw_ocr_text"
        case processedAt = "processed_at"
    }
}

// MARK: - Profile Models

// Used for decoding OCR response (Groq returns "name")
struct MedicationItem: Codable, Identifiable {
    var id = UUID()
    var name: String
    var dose: String
    var frequency: String

    enum CodingKeys: String, CodingKey {
        case name, dose, frequency
    }
}

// Used only when sending to /patients/create backend
struct MedicationItemRequest: Encodable {
    var drugName: String
    var dose: String
    var frequency: String

    enum CodingKeys: String, CodingKey {
        case drugName = "drug_name"
        case dose, frequency
    }
}

struct ExtractPrescriptionResponse: Codable {
    var medications: [MedicationItem]
    var rawText: String

    enum CodingKeys: String, CodingKey {
        case medications
        case rawText = "raw_text"
    }
}

struct CreateProfileRequest: Encodable {
    var patientName: String
    var age: Int
    var gender: String
    var dischargeDate: String
    var primaryCondition: String
    var conditionType: String
    var mobilityStatus: String
    var surgicalSite: String?
    var allergies: [String]
    var medications: [MedicationItemRequest]
    var followUpDate: String?
    var emergencyContact: String?

    enum CodingKeys: String, CodingKey {
        case patientName = "patient_name"
        case age, gender
        case dischargeDate = "discharge_date"
        case primaryCondition = "primary_condition"
        case conditionType = "condition_type"
        case mobilityStatus = "mobility_status"
        case surgicalSite = "surgical_site"
        case allergies, medications
        case followUpDate = "follow_up_date"
        case emergencyContact = "emergency_contact"
    }
}

struct CreateProfileResponse: Codable {
    var success: Bool
    var profileId: Int
    var message: String?

    enum CodingKeys: String, CodingKey {
        case success
        case profileId = "profile_id"
        case message
    }
}

// MARK: - Check-in Models

struct CheckinQuestion: Codable, Identifiable {
    var id: String
    var type: String
    var question: String
    var required: Bool?
    var scaleMin: Int?
    var scaleMax: Int?
    var scaleLowLabel: String?
    var scaleHighLabel: String?
    var options: [String]?

    enum CodingKeys: String, CodingKey {
        case id, type, question, required, options
        case scaleMin = "scale_min"
        case scaleMax = "scale_max"
        case scaleLowLabel = "scale_low_label"
        case scaleHighLabel = "scale_high_label"
    }
}

struct GenerateCheckinResponse: Codable {
    var checkinId: Int
    var dayNumber: Int
    var questions: [CheckinQuestion]
    var alreadyCompleted: Bool

    enum CodingKeys: String, CodingKey {
        case checkinId = "checkin_id"
        case dayNumber = "day_number"
        case questions
        case alreadyCompleted = "already_completed"
    }
}

struct SubmitCheckinResponse: Codable {
    var success: Bool
    var checkinId: Int
    var needsAttention: Bool

    enum CodingKeys: String, CodingKey {
        case success
        case checkinId = "checkin_id"
        case needsAttention = "needs_attention"
    }
}

// MARK: - API Service

class APIService {
    static let shared = APIService()
    private let base = Config.apiBase
    private let patientID = Config.patientRecordID

    // Every request gets the ngrok header so the tunnel doesn't intercept it
    private func makeRequest(_ url: URL, method: String = "GET") -> URLRequest {
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("true", forHTTPHeaderField: "ngrok-skip-browser-warning")
        return req
    }

    // MARK: - Prescription Upload (multipart)
    func uploadPrescriptionImage(_ imageData: Data) async throws -> PrescriptionUploadResponse {
        let url = URL(string: "\(base)/ingest/prescription-image")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("true", forHTTPHeaderField: "ngrok-skip-browser-warning")

        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"prescription.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = body
        request.timeoutInterval = 120

        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode(PrescriptionUploadResponse.self, from: data)
    }

    // MARK: - Profile

    func fetchProfile() async throws -> PatientProfile {
        let url = URL(string: "\(base)/patients/\(patientID)/full-profile")!
        let req = makeRequest(url)
        let (data, _) = try await URLSession.shared.data(for: req)
        return try JSONDecoder().decode(PatientProfile.self, from: data)
    }

    func fetchMedications(profileId: Int? = nil) async throws -> [Medication] {
        let id = profileId ?? patientID
        let url = URL(string: "\(base)/patients/\(id)/medications")!
        let req = makeRequest(url)
        let (data, _) = try await URLSession.shared.data(for: req)
        print("[DEBUG] fetchMedications raw: \(String(data: data, encoding: .utf8) ?? "nil")")

        struct MedsResponse: Codable {
            let medications: [ProfileMedication]
        }
        struct ProfileMedication: Codable {
            let drug_name: String
            let dose: String
            let frequency: String
            let timing: [String]
        }

        let response = try JSONDecoder().decode(MedsResponse.self, from: data)
        return response.medications.map {
            Medication(
                drugName: $0.drug_name,
                dose: $0.dose,
                frequency: $0.frequency,
                timing: $0.timing,
                route: "oral"
            )
        }
    }
    
    func createProfile(_ request: CreateProfileRequest) async throws -> CreateProfileResponse {
        let url = URL(string: "\(base)/patients/create")!
        var req = makeRequest(url, method: "POST")
        req.timeoutInterval = 30
        req.httpBody = try JSONEncoder().encode(request)
        let (data, response) = try await URLSession.shared.data(for: req)

        let httpResponse = response as? HTTPURLResponse
        print("[DEBUG] createProfile status: \(httpResponse?.statusCode ?? -1)")
        print("[DEBUG] createProfile response: \(String(data: data, encoding: .utf8) ?? "nil")")

        return try JSONDecoder().decode(CreateProfileResponse.self, from: data)
    }

    // MARK: - Care

    func fetchDailyCheckin(day: Int) async throws -> CheckinResponse {
        let url = URL(string: "\(base)/care/checkin")!
        var req = makeRequest(url, method: "POST")
        req.httpBody = try JSONEncoder().encode([
            "patient_record_id": patientID,
            "day_since_discharge": day
        ])
        let (data, _) = try await URLSession.shared.data(for: req)
        return try JSONDecoder().decode(CheckinResponse.self, from: data)
    }

    func sendChatMessage(message: String, sessionId: String?, day: Int) async throws -> ChatResponse {
        let url = URL(string: "\(base)/care/chat")!
        var req = makeRequest(url, method: "POST")

        struct ChatRequest: Encodable {
            let patient_record_id: Int
            let message: String
            let day_since_discharge: Int
            let session_id: String?
        }

        req.httpBody = try JSONEncoder().encode(ChatRequest(
            patient_record_id: patientID,
            message: message,
            day_since_discharge: day,
            session_id: sessionId
        ))
        let (data, _) = try await URLSession.shared.data(for: req)
        return try JSONDecoder().decode(ChatResponse.self, from: data)
    }

    func confirmMedication(drugName: String, timeSlot: String, confirmed: Bool) async throws {
        let url = URL(string: "\(base)/care/confirm-medication")!
        var req = makeRequest(url, method: "POST")

        struct ConfirmRequest: Encodable {
            let patient_record_id: Int
            let medication_name: String
            let scheduled_time: String
            let confirmed: Bool
        }

        req.httpBody = try JSONEncoder().encode(ConfirmRequest(
            patient_record_id: patientID,
            medication_name: drugName,
            scheduled_time: timeSlot,
            confirmed: confirmed
        ))
        _ = try await URLSession.shared.data(for: req)
    }

    func triggerSOS() async throws -> ChatResponse {
        return try await sendChatMessage(
            message: "SOS — Patient triggered emergency alert button",
            sessionId: nil,
            day: 1
        )
    }

    func generateCheckin(profileId: Int) async throws -> GenerateCheckinResponse {
        let url = URL(string: "\(base)/patients/\(profileId)/checkin/today")!
        var req = makeRequest(url)
        req.timeoutInterval = 60
        let (data, _) = try await URLSession.shared.data(for: req)
        print("[DEBUG] checkin response: \(String(data: data, encoding: .utf8) ?? "nil")")
        return try JSONDecoder().decode(GenerateCheckinResponse.self, from: data)
    }

    func submitCheckin(checkinId: Int, answers: [String: Any]) async throws -> SubmitCheckinResponse {
        let url = URL(string: "\(base)/patients/checkin/submit")!
        var req = makeRequest(url, method: "POST")
        req.timeoutInterval = 30

        var body: [String: Any] = ["checkin_id": checkinId, "answers": answers]
        body["profile_id"] = UserDefaults.standard.integer(forKey: "profileId")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, _) = try await URLSession.shared.data(for: req)
        return try JSONDecoder().decode(SubmitCheckinResponse.self, from: data)
    }

    func extractPrescription(imageBase64: String) async throws -> ExtractPrescriptionResponse {
        let url = URL(string: "\(base)/patients/prescription/extract")!
        var req = makeRequest(url, method: "POST")
        req.timeoutInterval = 45
        req.httpBody = try JSONSerialization.data(withJSONObject: ["image_base64": imageBase64])
        let (data, _) = try await URLSession.shared.data(for: req)
        print("[DEBUG] prescription extract: \(String(data: data, encoding: .utf8) ?? "nil")")
        return try JSONDecoder().decode(ExtractPrescriptionResponse.self, from: data)
    }

    // MARK: - Dashboard

    func fetchRiskData() async throws -> DashboardPatientDetail {
        let url = URL(string: "\(base)/dashboard/patient/\(patientID)")!
        let req = makeRequest(url)
        let (data, _) = try await URLSession.shared.data(for: req)
        return try JSONDecoder().decode(DashboardPatientDetail.self, from: data)
    }
}
