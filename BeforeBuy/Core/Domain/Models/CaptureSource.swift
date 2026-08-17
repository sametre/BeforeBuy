import Foundation

enum CaptureSource: String, Codable, CaseIterable, Sendable {
    case photoLibrary
    case camera
    case shareExtension
    case url
    case clipboard
}
