import Foundation

/// O que o app e o widget dividem pelo App Group (#340).
enum Shared {
    static let group = "group.dev.nunesvictor.widgetspike"

    /// O App Group funciona se o iOS dá a pasta dele: sem a permissão na
    /// assinatura, volta nil. (O UserDefaults(suiteName:) não serve de
    /// prova: sem a permissão, ele grava num arquivo só do app.)
    static var groupOK: Bool {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) != nil
    }

    static var defaults: UserDefaults? { UserDefaults(suiteName: group) }

    static var count: Int {
        get { defaults?.integer(forKey: "count") ?? 0 }
        set { defaults?.set(newValue, forKey: "count") }
    }
}
