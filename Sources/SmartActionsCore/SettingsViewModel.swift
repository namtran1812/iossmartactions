import Foundation

public actor SettingsViewModel {
    public static let shared = SettingsViewModel()

    public init() { }

    public struct Examples {
        public var focused: String
        public var diverse: String
    }

    private var currentTask: Task<Examples?, Never>? = nil

    /// Compute focused/diverse examples for the sample text with debouncing and cancellation.
    /// Returns examples or nil if the task is cancelled.
    public func computeExamples(sampleText: String, debounceMs: Int = 200) async -> Examples? {
        // cancel existing
        currentTask?.cancel()

        let task = Task<Examples?, Never> {
            try? await Task.sleep(nanoseconds: UInt64(debounceMs) * 1_000_000)
            if Task.isCancelled { return nil }

            let focused = await ExtractiveSummarizer.shared.summarize(text: sampleText, maxSentences: 2, lambda: 1.0)
            if Task.isCancelled { return nil }
            let diverse = await ExtractiveSummarizer.shared.summarize(text: sampleText, maxSentences: 2, lambda: 0.0)
            if Task.isCancelled { return nil }
            return Examples(focused: focused, diverse: diverse)
        }

        currentTask = task
        let result = await task.value
        // clear if it's our task
        if currentTask?.isCancelled == false {
            currentTask = nil
        }
        return result
    }

    public func cancel() {
        currentTask?.cancel()
        currentTask = nil
    }
}
