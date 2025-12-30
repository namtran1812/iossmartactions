import Foundation
import CoreData

public struct HistoryEntry: Codable, Identifiable {
    public let id: UUID
    public let intentType: String
    public let inputPreview: String?
    public let outputSummary: String
    public let parametersJSON: String
    public let createdAt: Date

    public init(id: UUID, intentType: String, inputPreview: String?, outputSummary: String, parametersJSON: String, createdAt: Date) {
        self.id = id
        self.intentType = intentType
        self.inputPreview = inputPreview
        self.outputSummary = outputSummary
        self.parametersJSON = parametersJSON
        self.createdAt = createdAt
    }
}

public class HistoryStore {
    public static let shared = HistoryStore()

    public var saveHistoryEnabled: Bool = false

    private let container: NSPersistentContainer

    private init(inMemory: Bool = false) {
        let model = HistoryStore.makeModel()
        container = NSPersistentContainer(name: "HistoryStore", managedObjectModel: model)

        let storeURL: URL? = {
            guard !inMemory else { return URL(fileURLWithPath: "/dev/null") }
            let fm = FileManager.default
            if let docs = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
                try? fm.createDirectory(at: docs, withIntermediateDirectories: true)
                return docs.appendingPathComponent("SmartActionsHistory.sqlite")
            }
            return nil
        }()

        if let url = storeURL {
            let description = NSPersistentStoreDescription(url: url)
#if os(iOS) || os(tvOS) || os(watchOS)
            description.setOption(FileProtectionType.complete as NSObject, forKey: NSPersistentStoreFileProtectionKey)
#endif
            container.persistentStoreDescriptions = [description]
        } else if inMemory {
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            container.persistentStoreDescriptions = [description]
        }

        container.loadPersistentStores { _, error in
            if let err = error {
                // In production, report via OSLog. For scaffold, print.
                print("Failed to load history store: \(err)")
            }
        }
    }

    // Exposed convenience initializer for tests
    convenience internal init(testInMemory: Bool) {
        self.init(inMemory: testInMemory)
    }

    // Programmatic model
    private static func makeModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()

        let entity = NSEntityDescription()
        entity.name = "HistoryEntity"
        entity.managedObjectClassName = "NSManagedObject"

        var properties: [NSAttributeDescription] = []

        let id = NSAttributeDescription()
        id.name = "id"
        id.attributeType = .UUIDAttributeType
        id.isOptional = false
        properties.append(id)

        let intentType = NSAttributeDescription()
        intentType.name = "intentType"
        intentType.attributeType = .stringAttributeType
        intentType.isOptional = false
        properties.append(intentType)

        let inputPreview = NSAttributeDescription()
        inputPreview.name = "inputPreview"
        inputPreview.attributeType = .stringAttributeType
        inputPreview.isOptional = true
        properties.append(inputPreview)

        let outputSummary = NSAttributeDescription()
        outputSummary.name = "outputSummary"
        outputSummary.attributeType = .stringAttributeType
        outputSummary.isOptional = false
        properties.append(outputSummary)

        let parametersJSON = NSAttributeDescription()
        parametersJSON.name = "parametersJSON"
        parametersJSON.attributeType = .stringAttributeType
        parametersJSON.isOptional = false
        properties.append(parametersJSON)

        let createdAt = NSAttributeDescription()
        createdAt.name = "createdAt"
        createdAt.attributeType = .dateAttributeType
        createdAt.isOptional = false
        properties.append(createdAt)

        entity.properties = properties
        model.entities = [entity]
        return model
    }

    public func save(entry: HistoryEntry) {
        guard saveHistoryEnabled else { return }
        let context = container.viewContext
        let obj = NSEntityDescription.insertNewObject(forEntityName: "HistoryEntity", into: context)
        obj.setValue(entry.id, forKey: "id")
        obj.setValue(entry.intentType, forKey: "intentType")
        obj.setValue(entry.inputPreview, forKey: "inputPreview")
        obj.setValue(entry.outputSummary, forKey: "outputSummary")
        obj.setValue(entry.parametersJSON, forKey: "parametersJSON")
        obj.setValue(entry.createdAt, forKey: "createdAt")

        do {
            try context.save()
        } catch {
            print("Failed to save history entry: \(error)")
        }
    }

    public func fetch(limit: Int = 50) -> [HistoryEntry] {
        let context = container.viewContext
        let req = NSFetchRequest<NSManagedObject>(entityName: "HistoryEntity")
        req.fetchLimit = limit
        req.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]

        do {
            let results = try context.fetch(req)
            return results.compactMap { obj in
                guard let id = obj.value(forKey: "id") as? UUID,
                      let intentType = obj.value(forKey: "intentType") as? String,
                      let outputSummary = obj.value(forKey: "outputSummary") as? String,
                      let parametersJSON = obj.value(forKey: "parametersJSON") as? String,
                      let createdAt = obj.value(forKey: "createdAt") as? Date
                else { return nil }

                let inputPreview = obj.value(forKey: "inputPreview") as? String
                return HistoryEntry(id: id, intentType: intentType, inputPreview: inputPreview, outputSummary: outputSummary, parametersJSON: parametersJSON, createdAt: createdAt)
            }
        } catch {
            print("Failed to fetch history: \(error)")
            return []
        }
    }

    public func delete(id: UUID) {
        let context = container.viewContext
        let req = NSFetchRequest<NSManagedObject>(entityName: "HistoryEntity")
        req.predicate = NSPredicate(format: "id == %@", id as CVarArg)

        do {
            let results = try context.fetch(req)
            for obj in results { context.delete(obj) }
            try context.save()
        } catch {
            print("Failed to delete history entry: \(error)")
        }
    }

    public func clearAll() {
        let context = container.viewContext
        let req = NSFetchRequest<NSFetchRequestResult>(entityName: "HistoryEntity")
        let delete = NSBatchDeleteRequest(fetchRequest: req)
        do {
            try container.persistentStoreCoordinator.execute(delete, with: context)
            try context.save()
        } catch {
            print("Failed to clear history: \(error)")
        }
    }
}
