import SwiftUI
import SwiftData

@main
struct PC3App: App {
    var body: some Scene {
        WindowGroup {
            DocenteListView()
        }
        .modelContainer(for: Docente.self)
    }
}
