import SwiftData
import SwiftUI

@main struct MyApp: App {
    private let modelContainer: ModelContainer
    @State private var lexiconStore = LexiconStore()
    @State private var exampleSentenceStore = ExampleSentenceStore()
    @State private var speechServices = SpeechServices()
    @State private var progressStore: NumbersProgressStore

    init() {
        let container = NumbersProgressContainer.make()
        modelContainer = container
        _progressStore = State(initialValue: NumbersProgressStore(modelContext: container.mainContext))
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                ContentView(store: lexiconStore)
            }
            .environment(speechServices)
            .environment(progressStore)
            .environment(exampleSentenceStore)
            .task {
                speechServices.ensurePrepared()
            }
        }
        #if os(macOS)
        .defaultSize(width: 420, height: 720)
        #endif
        .modelContainer(modelContainer)
    }
}
