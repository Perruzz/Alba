import Foundation
import UIKit

enum SecureFileSubfolder: String {
    case labReports = "LabReports"
    case mealPhotos = "MealPhotos"
    case outfitPhotos = "OutfitPhotos"
    case appointments = "Appointments"
    case weeklyPDFs = "WeeklyPDFs"
}

enum SecureFileStore {
    private static var rootDirectory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("Alba/Files", isDirectory: true)
    }

    static func ensureDirectoryExists(_ url: URL) throws {
        let fm = FileManager.default
        if !fm.fileExists(atPath: url.path) {
            try fm.createDirectory(at: url, withIntermediateDirectories: true, attributes: [
                .protectionKey: FileProtectionType.complete
            ])
        }
    }

    @discardableResult
    static func saveData(_ data: Data, subfolder: SecureFileSubfolder, fileName: String) throws -> String {
        let folderURL = rootDirectory.appendingPathComponent(subfolder.rawValue, isDirectory: true)
        try ensureDirectoryExists(folderURL)
        let sanitizedName = fileName.replacingOccurrences(of: "/", with: "_")
        let destination = folderURL.appendingPathComponent(sanitizedName)
        try data.write(to: destination, options: [.atomic, .completeFileProtection])
        return "\(subfolder.rawValue)/\(sanitizedName)"
    }

    static func saveJPEG(_ image: UIImage, subfolder: SecureFileSubfolder, prefix: String = "img") throws -> String {
        let data = image.jpegData(compressionQuality: 0.82) ?? Data()
        let name = "\(prefix)_\(UUID().uuidString).jpg"
        return try saveData(data, subfolder: subfolder, fileName: name)
    }

    static func fileURL(forRelativePath relativePath: String) -> URL {
        rootDirectory.appendingPathComponent(relativePath)
    }

    static func loadData(forRelativePath relativePath: String) -> Data? {
        let url = fileURL(forRelativePath: relativePath)
        return try? Data(contentsOf: url)
    }

    static func loadImage(forRelativePath relativePath: String?) -> UIImage? {
        guard let relativePath, let data = loadData(forRelativePath: relativePath) else { return nil }
        return UIImage(data: data)
    }

    static func deleteFile(forRelativePath relativePath: String?) {
        guard let relativePath else { return }
        let url = fileURL(forRelativePath: relativePath)
        try? FileManager.default.removeItem(at: url)
    }

    static func deleteAllStoredFiles() {
        try? FileManager.default.removeItem(at: rootDirectory)
    }
}
