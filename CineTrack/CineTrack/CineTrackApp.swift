import SwiftUI
import SwiftData

@main
struct CineTrackApp: App {

    var body: some Scene {

        WindowGroup {
            ContentView()
        }
        .modelContainer(for: SavedMovie.self)
    }
}
