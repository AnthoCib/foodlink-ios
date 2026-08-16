import Foundation
import CoreData
import FoodLinkCore

/// Core Data sin .xcdatamodeld: suficiente para demostrar persistencia local en el MVP.
final class AlmacenSesionCoreData: AlmacenSesion {
    private let container: NSPersistentContainer
    private let entityName = "SessionCache"
    private let currentKey = "current"

    init(inMemory: Bool = false) {
        let model = NSManagedObjectModel()
        let entity = NSEntityDescription()
        entity.name = entityName
        entity.managedObjectClassName = "NSManagedObject"

        let key = NSAttributeDescription()
        key.name = "key"
        key.attributeType = .stringAttributeType
        key.isOptional = false

        let payload = NSAttributeDescription()
        payload.name = "payload"
        payload.attributeType = .binaryDataAttributeType
        payload.isOptional = false

        entity.properties = [key, payload]
        model.entities = [entity]

        container = NSPersistentContainer(name: "FoodLinkLocal", managedObjectModel: model)
        if inMemory {
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            container.persistentStoreDescriptions = [description]
        }

        container.loadPersistentStores { _, error in
            if let error { print("[FoodLink] Core Data: \(error)") }
        }
    }

    func guardar(_ sesion: SesionUsuario) throws {
        let data = try JSONEncoder().encode(sesion)
        var resultError: Error?
        container.viewContext.performAndWait {
            do {
                let object = try fetchCurrent() ?? NSEntityDescription.insertNewObject(
                    forEntityName: entityName,
                    into: container.viewContext
                )
                object.setValue(currentKey, forKey: "key")
                object.setValue(data, forKey: "payload")
                try container.viewContext.save()
            } catch { resultError = error }
        }
        if let resultError { throw resultError }
    }

    func obtener() throws -> SesionUsuario? {
        var value: SesionUsuario?
        var resultError: Error?
        container.viewContext.performAndWait {
            do {
                guard let object = try fetchCurrent(),
                      let data = object.value(forKey: "payload") as? Data else {
                    value = nil
                    return
                }
                value = try JSONDecoder().decode(SesionUsuario.self, from: data)
            } catch { resultError = error }
        }
        if let resultError { throw resultError }
        return value
    }

    func limpiar() throws {
        var resultError: Error?
        container.viewContext.performAndWait {
            do {
                if let object = try fetchCurrent() {
                    container.viewContext.delete(object)
                    try container.viewContext.save()
                }
            } catch { resultError = error }
        }
        if let resultError { throw resultError }
    }

    private func fetchCurrent() throws -> NSManagedObject? {
        let request = NSFetchRequest<NSManagedObject>(entityName: entityName)
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "key == %@", currentKey)
        return try container.viewContext.fetch(request).first
    }
}
