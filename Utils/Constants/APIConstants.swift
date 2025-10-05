import Foundation

enum APIConstants {
    static let baseURL = URL(string: "https://korolevst.supertest.beast-inside.kz")!
    static let sampleEndpoint = URL(string: "/air/example", relativeTo: baseURL)!
    static let defaultTimeout: TimeInterval = 20
}
