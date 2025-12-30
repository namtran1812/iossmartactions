import Foundation

public enum SummaryStyle: String, Codable, CaseIterable {
    case brief
    case detailed
}

public enum OutputFormat: String, Codable, CaseIterable {
    case paragraph
    case bullets
}

public enum Tone: String, Codable {
    case neutral
    case friendly
    case formal
}

public enum ConfidenceThreshold: String, Codable {
    case low
    case medium
    case high
}

public enum Visibility: String, Codable {
    case `private`
    case pinned
}

public enum RetentionPolicy: String, Codable, CaseIterable {
    case never
    case sevenDays = "7_days"
    case thirtyDays = "30_days"
    case forever

    public func cutoffDate() -> Date? {
        switch self {
        case .never:
            return nil
        case .sevenDays:
            return Calendar.current.date(byAdding: .day, value: -7, to: Date())
        case .thirtyDays:
            return Calendar.current.date(byAdding: .day, value: -30, to: Date())
        case .forever:
            return nil
        }
    }
}