import Foundation

public final class JSONLinesPartTimeWorkEventStore: PartTimeWorkEventStoring {
    private let fileURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(fileURL: URL) {
        self.fileURL = fileURL

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        self.encoder = encoder

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder
    }

    public func loadEvents() throws -> PartTimeEventLoadResult {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return PartTimeEventLoadResult(events: [], warningMessage: nil)
        }

        let data = try Data(contentsOf: fileURL)
        guard !data.isEmpty else {
            return PartTimeEventLoadResult(events: [], warningMessage: nil)
        }

        let lines = String(decoding: data, as: UTF8.self).split(whereSeparator: \.isNewline)
        var validEvents: [PartTimeWorkEvent] = []
        var hasCorruptedLines = false

        for line in lines {
            do {
                validEvents.append(try decoder.decode(PartTimeWorkEvent.self, from: Data(line.utf8)))
            } catch {
                hasCorruptedLines = true
            }
        }

        validEvents.sort(by: PartTimeWorkEvent.sortAscending)

        guard hasCorruptedLines else {
            return PartTimeEventLoadResult(events: validEvents, warningMessage: nil)
        }

        let warningMessage: String
        do {
            let backupURL = backupURLForCorruptedFile()
            try FileManager.default.copyItem(at: fileURL, to: backupURL)
            try replaceAll(with: validEvents)
            warningMessage = "检测到损坏工时记录，已跳过异常行并备份原文件。"
        } catch {
            warningMessage = "检测到损坏工时记录，已跳过异常行，但原文件备份失败：\(error.localizedDescription)"
        }

        return PartTimeEventLoadResult(events: validEvents, warningMessage: warningMessage)
    }

    public func append(_ event: PartTimeWorkEvent) throws {
        try ensureParentDirectoryExists()

        var line = try encoder.encode(event)
        line.append(0x0A)

        if FileManager.default.fileExists(atPath: fileURL.path) {
            let handle = try FileHandle(forWritingTo: fileURL)
            defer {
                try? handle.close()
            }
            try handle.seekToEnd()
            try handle.write(contentsOf: line)
        } else {
            try line.write(to: fileURL, options: .atomic)
        }
    }

    public func replaceAll(with events: [PartTimeWorkEvent]) throws {
        try ensureParentDirectoryExists()
        var data = Data()
        for event in events.sorted(by: PartTimeWorkEvent.sortAscending) {
            var line = try encoder.encode(event)
            line.append(0x0A)
            data.append(line)
        }
        try data.write(to: fileURL, options: .atomic)
    }

    private func ensureParentDirectoryExists() throws {
        let directory = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    private func backupURLForCorruptedFile() -> URL {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withDashSeparatorInDate, .withColonSeparatorInTime]
        let timestamp = formatter.string(from: Date()).replacingOccurrences(of: ":", with: "-")
        return fileURL.deletingPathExtension().appendingPathExtension("corrupted-\(timestamp).jsonl")
    }
}
