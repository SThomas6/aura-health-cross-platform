import CryptoKit
import Foundation
import Security
import UIKit

/// Encrypted photo storage. Photos are AES-256-GCM-encrypted with a per-app
/// key generated on first launch and stored in the iOS Keychain. iOS-side
/// equivalent of the Android symptom-photos cipher.
///
/// Files live under `Application Support/symptom_photos/<uuid>.enc` so they
/// survive backups but never appear in the user's Photo Library.
@MainActor
final class PhotoService {
    static let shared = PhotoService()

    private let keychainService = "com.steffan.AuraHealth.photoKey"
    private let keychainAccount = "default"

    /// Save the JPEG-compressed image to disk encrypted, return the new ID.
    func save(image: UIImage, quality: CGFloat = 0.85) throws -> UUID {
        guard let jpeg = image.jpegData(compressionQuality: quality) else {
            throw PhotoServiceError.encodeFailed
        }
        let key = try loadOrCreateKey()
        let sealed = try AES.GCM.seal(jpeg, using: key)
        guard let combined = sealed.combined else {
            throw PhotoServiceError.encryptFailed
        }
        let id = UUID()
        let url = try fileURL(for: id)
        try combined.write(to: url, options: .atomic)
        return id
    }

    /// Decrypts the photo if present; returns nil on missing file or decrypt failure.
    func load(id: UUID) -> UIImage? {
        guard let url = try? fileURL(for: id),
              FileManager.default.fileExists(atPath: url.path),
              let combined = try? Data(contentsOf: url),
              let key = try? loadOrCreateKey(),
              let box = try? AES.GCM.SealedBox(combined: combined),
              let jpeg = try? AES.GCM.open(box, using: key) else {
            return nil
        }
        return UIImage(data: jpeg)
    }

    /// Delete the encrypted file backing this photo. No-op if missing.
    func delete(id: UUID) {
        guard let url = try? fileURL(for: id) else { return }
        try? FileManager.default.removeItem(at: url)
    }

    /// Bulk delete used by `SymptomStore` when a log is removed (the SQLite
    /// FK cascade clears the rows, but the encrypted files need explicit
    /// removal — they're not in the DB).
    func deleteAll(ids: [UUID]) {
        ids.forEach(delete)
    }

    // MARK: - Key management

    private func loadOrCreateKey() throws -> SymmetricKey {
        if let existing = readKeyFromKeychain() {
            return existing
        }
        let key = SymmetricKey(size: .bits256)
        try storeKeyInKeychain(key)
        return key
    }

    private func readKeyFromKeychain() -> SymmetricKey? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status == errSecSuccess, let data = item as? Data else { return nil }
        return SymmetricKey(data: data)
    }

    private func storeKeyInKeychain(_ key: SymmetricKey) throws {
        let data = key.withUnsafeBytes { Data($0) }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
            kSecValueData as String: data
        ]
        let status = SecItemAdd(query as CFDictionary, nil)
        if status == errSecDuplicateItem {
            let updateQuery: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: keychainService,
                kSecAttrAccount as String: keychainAccount
            ]
            let attrs: [String: Any] = [kSecValueData as String: data]
            let updateStatus = SecItemUpdate(updateQuery as CFDictionary, attrs as CFDictionary)
            guard updateStatus == errSecSuccess else {
                throw PhotoServiceError.keychainFailed(updateStatus)
            }
        } else if status != errSecSuccess {
            throw PhotoServiceError.keychainFailed(status)
        }
    }

    // MARK: - File system

    private func fileURL(for id: UUID) throws -> URL {
        let base = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let dir = base.appendingPathComponent("symptom_photos", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            // Exclude from iCloud backup — encrypted blobs are local-only.
            var resourceValues = URLResourceValues()
            resourceValues.isExcludedFromBackup = true
            var dirCopy = dir
            try? dirCopy.setResourceValues(resourceValues)
        }
        return dir.appendingPathComponent("\(id.uuidString).enc")
    }
}

enum PhotoServiceError: Error, LocalizedError {
    case encodeFailed
    case encryptFailed
    case keychainFailed(OSStatus)

    var errorDescription: String? {
        switch self {
        case .encodeFailed: return "Couldn't compress the photo for encryption."
        case .encryptFailed: return "Couldn't encrypt the photo."
        case .keychainFailed(let s): return "Keychain error \(s)."
        }
    }
}
