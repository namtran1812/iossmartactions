import Foundation

public class SettingsStore {
    public static let shared = SettingsStore()

    private let defaults = UserDefaults(suiteName: "com.smartactions.settings") ?? .standard

    private enum Keys {
        static let saveHistory = "saveHistoryEnabled"
        static let retention = "retentionPolicy"
        static let modelInfo = "modelInfo"
        static let debugLogging = "debugLogging"
        static let mmrLambda = "mmrLambda"
    }

    public var saveHistoryEnabled: Bool {
        get { defaults.bool(forKey: Keys.saveHistory) }
        set { defaults.set(newValue, forKey: Keys.saveHistory) }
    }

    public var retentionPolicy: RetentionPolicy {
        get {
            if let raw = defaults.string(forKey: Keys.retention), let p = RetentionPolicy(rawValue: raw) {
                return p
            }
            return .thirtyDays
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.retention)
        }
    }

    /// Last loaded model description (e.g. "CoreML: ParaphraseLite" or "ToyProvider")
    public var lastLoadedModelInfo: String? {
        get { defaults.string(forKey: Keys.modelInfo) }
        set { defaults.set(newValue, forKey: Keys.modelInfo) }
    }

    public var debugLoggingEnabled: Bool {
        get { defaults.bool(forKey: Keys.debugLogging) }
        set { defaults.set(newValue, forKey: Keys.debugLogging) }
    }

    /// MMR lambda (0..1) controls relevance vs diversity. Default = 0.7
    public var mmrLambda: Float {
        get {
            let v = defaults.object(forKey: Keys.mmrLambda) as? NSNumber
            return v?.floatValue ?? 0.7
        }
        set {
            defaults.set(NSNumber(value: newValue), forKey: Keys.mmrLambda)
        }
    }

    private init() {}
}
