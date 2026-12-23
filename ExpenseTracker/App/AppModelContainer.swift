import Foundation
import SwiftData

enum AppModelContainer {
    static let shared: ModelContainer = {
        do {
            return try make()
        } catch {
            fatalError("Không thể khởi tạo SwiftData: \(error)")
        }
    }()

    static func make(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema([Transaction.self, ImportLog.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
