import Foundation

struct CodingTask: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let category: String
    let prompt: String
    let details: String
    let examples: String
    let starterCode: String
}

struct CheckResult: Codable, Identifiable {
    let id = UUID()
    let name: String
    let passed: Bool
    let message: String

    enum CodingKeys: String, CodingKey { case name, passed, message }
}

struct RunResponse: Codable {
    let passed: Bool
    let checks: [CheckResult]
    let stdout: String
    let stderr: String
}
