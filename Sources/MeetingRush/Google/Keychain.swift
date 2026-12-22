import Foundation
import Security

/// Stores one generic-password item per service and account in the login keychain.
enum Keychain {
    struct ReadError: Error {
        let status: OSStatus
    }

    /// The item's data, or nil when there's no such item; throws when the item exists but can't be read.
    static func read(service: String, account: String) throws -> Data? {
        var result: CFTypeRef?
        let status = SecItemCopyMatching([
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account,
            kSecReturnData: true,
            kSecMatchLimit: kSecMatchLimitOne,
        ] as CFDictionary, &result)
        if status == errSecItemNotFound {
            return nil
        }
        guard status == errSecSuccess, let data = result as? Data else {
            throw ReadError(status: status)
        }
        return data
    }

    static func write(_ data: Data, service: String, account: String) {
        let query = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account,
        ] as CFDictionary
        if SecItemUpdate(query, [kSecValueData: data] as CFDictionary) == errSecItemNotFound {
            var item = query as! [CFString: Any]
            item[kSecValueData] = data
            SecItemAdd(item as CFDictionary, nil)
        }
    }
}
