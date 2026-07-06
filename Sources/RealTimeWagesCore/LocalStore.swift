import Foundation

public struct LocalStore: Sendable {
    public var fileURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(fileURL: URL) {
        self.fileURL = fileURL
        self.encoder = JSONEncoder()
        self.decoder = JSONDecoder()
        self.encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        self.encoder.dateEncodingStrategy = .iso8601
        self.decoder.dateDecodingStrategy = .iso8601
    }

    public static func applicationSupportStore(
        appName: String = "RealTimeWages",
        fileManager: FileManager = .default
    ) throws -> LocalStore {
        let baseURL = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let directory = baseURL.appendingPathComponent(appName, isDirectory: true)
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        return LocalStore(fileURL: directory.appendingPathComponent("app-state.json"))
    }

    public func load() throws -> AppDocument {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return AppDocument()
        }
        let data = try Data(contentsOf: fileURL)
        return try decoder.decode(AppDocument.self, from: data)
    }

    public func save(_ document: AppDocument) throws {
        let directory = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let data = try encoder.encode(document)
        try data.write(to: fileURL, options: [.atomic])
    }
}
