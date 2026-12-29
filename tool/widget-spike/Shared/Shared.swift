import Foundation

/// O que o app e o widget dividem pelo App Group (#340).
enum Shared {
    /// O grupo com que o app foi compilado.
    static let declared = "group.dev.nunesvictor.widgetspike"

    /// O grupo de verdade. O BariStore (como o AltStore e o SideStore)
    /// registra o grupo com o ID da equipe no fim ("<grupo>.<TEAMID>") e
    /// escreve o nome real na chave ALTAppGroups do Info.plist de cada
    /// pacote. Sem ela (um build assinado por outro caminho), o declarado.
    static var group: String {
        (Bundle.main.object(forInfoDictionaryKey: "ALTAppGroups") as? [String])?.first ?? declared
    }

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
