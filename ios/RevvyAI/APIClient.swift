import Foundation

enum APIError: LocalizedError {
    case badStatus(Int, String)
    case network(Error)
    var errorDescription: String? {
        switch self {
        case .badStatus(let code, let body): return "Server error \(code): \(body)"
        case .network(let e): return e.localizedDescription
        }
    }
}

struct APIClient {
    /// Set to your Vercel deployment.
    static var baseURL = URL(string: "https://revvyai-mbo10.vercel.app")!

    static func diagnose(
        audioURL: URL,
        vehicle: Vehicle,
        context: NoiseContext,
        state: String,
        deviceId: String,
        sessionId: String? = nil,
        followupAnswers: [String: Bool]? = nil
    ) async throws -> DiagnoseResponse {
        var fields: [String: String] = [
            "year": vehicle.year, "make": vehicle.make, "model": vehicle.model,
            "context": context.rawValue,
            "state": state.isEmpty ? "US" : state,
            "device_id": deviceId,
        ]
        if let sessionId { fields["session_id"] = sessionId }
        if let followupAnswers,
           let data = try? JSONSerialization.data(withJSONObject: followupAnswers),
           let json = String(data: data, encoding: .utf8) {
            fields["followup_answers"] = json
        }

        let audioData = try Data(contentsOf: audioURL)
        let request = try multipart(
            url: baseURL.appendingPathComponent("api/diagnose"),
            fields: fields,
            fileField: "audio", fileName: "noise.m4a",
            mime: "audio/mp4", fileData: audioData
        )
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.badStatus(0, "no response") }
        guard http.statusCode == 200 else {
            throw APIError.badStatus(http.statusCode, String(data: data, encoding: .utf8) ?? "")
        }
        do {
            return try JSONDecoder().decode(DiagnoseResponse.self, from: data)
        } catch {
            // Surface what the server actually sent so decode mismatches are debuggable.
            throw APIError.badStatus(http.statusCode, "decode failed: \(error)\nbody: \(String(data: data.prefix(400), encoding: .utf8) ?? "<non-utf8>")")
        }
    }

    static func sendFeedback(
        sessionId: String, deviceId: String, matched: Bool,
        actualRepairCode: String? = nil, invoiceTotalUSD: Int? = nil, state: String? = nil
    ) async {
        var body: [String: Any] = ["session_id": sessionId, "device_id": deviceId, "matched": matched]
        if let actualRepairCode { body["actual_repair_code"] = actualRepairCode }
        if let invoiceTotalUSD { body["invoice_total_usd"] = invoiceTotalUSD }
        if let state { body["state"] = state }
        var req = URLRequest(url: baseURL.appendingPathComponent("api/feedback"))
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)
        _ = try? await URLSession.shared.data(for: req) // fire and forget
    }

    private static func multipart(
        url: URL, fields: [String: String],
        fileField: String, fileName: String, mime: String, fileData: Data
    ) throws -> URLRequest {
        let boundary = "revvy-\(UUID().uuidString)"
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.timeoutInterval = 75 // Gemini + fallback can take up to ~60 s under load
        req.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()
        func append(_ s: String) { body.append(s.data(using: .utf8)!) }
        for (k, v) in fields {
            append("--\(boundary)\r\nContent-Disposition: form-data; name=\"\(k)\"\r\n\r\n\(v)\r\n")
        }
        append("--\(boundary)\r\nContent-Disposition: form-data; name=\"\(fileField)\"; filename=\"\(fileName)\"\r\nContent-Type: \(mime)\r\n\r\n")
        body.append(fileData)
        append("\r\n--\(boundary)--\r\n")
        req.httpBody = body
        return req
    }
}
